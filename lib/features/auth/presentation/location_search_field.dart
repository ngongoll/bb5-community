import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/app_localizations.dart';

class LocationSearchField extends StatefulWidget {
  const LocationSearchField({
    super.key,
    required this.onLocationSelected,
    this.initialCity,
    this.initialCountryCode,
    this.initialPostalCode,
    this.enabled = true,
  });

  final Function({
    required String city,
    required String countryCode,
    String? postalCode,
    required double latitude,
    required double longitude,
  }) onLocationSelected;

  final String? initialCity;
  final String? initialCountryCode;
  final String? initialPostalCode;
  final bool enabled;

  @override
  State<LocationSearchField> createState() => _LocationSearchFieldState();
}

class _LocationSearchFieldState extends State<LocationSearchField> {
  final _textEditingController = TextEditingController();
  final _focusNode = FocusNode();
  final _debounceTimer = DebounceTimer();
  OverlayEntry? _overlayEntry;
  final _layerLink = LayerLink();
  List<PlaceResult> _predictions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCity != null && widget.initialCity!.isNotEmpty) {
      _textEditingController.text = widget.initialCity!;
    }
    _textEditingController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textEditingController.removeListener(_onTextChanged);
    _textEditingController.dispose();
    _focusNode.dispose();
    _debounceTimer.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _onTextChanged() {
    final query = _textEditingController.text;
    _debounceTimer.run(() {
      if (query.length >= 2) {
        _searchPlaces(query);
      } else {
        _removeOverlay();
        setState(() => _predictions = []);
      }
    }, const Duration(milliseconds: 300));
  }

  Future<void> _searchPlaces(String query) async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final languageCode = Localizations.localeOf(context).languageCode;
      final uri = Uri.parse('https://nominatim.openstreetmap.org/search').replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': '1',
          'limit': '10',
          'countrycodes': 'de',
          'accept-language': languageCode,
        },
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': 'DiamondCommunityApp/1.0'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final results = data
            .map((json) => PlaceResult.fromJson(json))
            .where((p) => p.lat != null && p.lon != null)
            .toList();

        if (mounted) {
          setState(() {
            _predictions = results;
            _isLoading = false;
          });
          _showOverlay();
        }
      }
    } catch (e) {
      debugPrint('Nominatim search error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showOverlay() {
    _removeOverlay();
    if (_predictions.isEmpty) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 60),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300, maxWidth: 400),
            child: ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _predictions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final place = _predictions[index];
                return ListTile(
                  leading: const Icon(Icons.location_on_rounded),
                  title: Text(place.displayName),
                  subtitle: place.postalCode != null
                      ? Text('${place.postalCode} ${place.city}')
                      : Text(place.city),
                  onTap: () => _onPlaceSelected(place),
                );
              },
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _onPlaceSelected(PlaceResult place) {
    _textEditingController.text = place.displayName;
    _removeOverlay();
    setState(() => _predictions = []);

    if (place.lat != null && place.lon != null) {
      widget.onLocationSelected(
        city: place.city,
        countryCode: place.countryCode,
        postalCode: place.postalCode,
        latitude: place.lat!,
        longitude: place.lon!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CompositedTransformTarget(
      link: _layerLink,
      child: TextFormField(
        controller: _textEditingController,
        focusNode: _focusNode,
        enabled: widget.enabled,
        decoration: InputDecoration(
          labelText: l10n.locationLabel,
          hintText: l10n.locationSearchHint,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.location_on_rounded),
          suffixIcon: _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : _textEditingController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _textEditingController.clear();
                        _removeOverlay();
                        setState(() => _predictions = []);
                      },
                    )
                  : null,
        ),
        onTap: () {
          if (_textEditingController.text.length >= 2 && _predictions.isNotEmpty) {
            _showOverlay();
          }
        },
      ),
    );
  }
}

class PlaceResult {
  PlaceResult({
    required this.placeId,
    required this.displayName,
    required this.city,
    required this.countryCode,
    this.postalCode,
    this.lat,
    this.lon,
    this.type,
  });

  final String placeId;
  final String displayName;
  final String city;
  final String countryCode;
  final String? postalCode;
  final double? lat;
  final double? lon;
  final String? type;

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? {};

    String city = '';
    String countryCode = '';
    String? postalCode;

    if (address['city'] != null) {
      city = address['city'].toString();
    } else if (address['town'] != null) {
      city = address['town'].toString();
    } else if (address['village'] != null) {
      city = address['village'].toString();
    } else if (address['municipality'] != null) {
      city = address['municipality'].toString();
    } else if (address['suburb'] != null) {
      city = address['suburb'].toString();
    } else if (address['county'] != null) {
      city = address['county'].toString();
    }

    if (address['country_code'] != null) {
      countryCode = address['country_code'].toString().toUpperCase();
    }

    if (address['postcode'] != null) {
      postalCode = address['postcode'].toString();
    }

    double? lat;
    double? lon;
    if (json['lat'] != null) {
      lat = (json['lat'] is num) ? (json['lat'] as num).toDouble() : double.tryParse(json['lat'].toString());
    }
    if (json['lon'] != null) {
      lon = (json['lon'] is num) ? (json['lon'] as num).toDouble() : double.tryParse(json['lon'].toString());
    }

    return PlaceResult(
      placeId: json['place_id']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      city: city,
      countryCode: countryCode,
      postalCode: postalCode,
      lat: lat,
      lon: lon,
      type: json['type']?.toString(),
    );
  }
}

class DebounceTimer {
  Timer? _timer;

  void run(void Function() callback, Duration duration) {
    _timer?.cancel();
    _timer = Timer(duration, callback);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}