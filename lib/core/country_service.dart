import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Country {
  const Country({
    required this.nameEn,
    this.nameDe,
    required this.alpha2,
    required this.alpha3,
    required this.countryCode,
    required this.region,
    required this.subRegion,
  });

  final String nameEn;
  final String? nameDe;
  final String alpha2;
  final String alpha3;
  final String countryCode;
  final String region;
  final String subRegion;

  String getLocalizedName(String locale) {
    if (locale == 'de' && nameDe != null) {
      return nameDe!;
    }
    return nameEn;
  }

factory Country.fromJson(Map<String, dynamic> json) {
    debugPrint('Parsing country: ${json['name']} - ${json['alpha-2']}');
    return Country(
      nameEn: (json['name'] ?? '') as String,
      nameDe: null,
      alpha2: (json['alpha-2'] ?? '') as String,
      alpha3: (json['alpha-3'] ?? '') as String,
      countryCode: (json['country-code'] ?? '') as String,
      region: (json['region'] ?? '') as String,
      subRegion: (json['sub-region'] ?? '') as String,
    );
  }
}

class CountryService {
  static final CountryService _instance = CountryService._internal();
  factory CountryService() => _instance;
  CountryService._internal();

  List<Country>? _countries;
  Map<String, Country>? _countriesByAlpha2;

  Future<List<Country>> loadCountries() async {
    if (_countries != null) return _countries!;

    try {
      debugPrint('Loading countries from assets...');
      final jsonString = await rootBundle.loadString('assets/json/all.json');
      debugPrint('Loaded JSON string length: ${jsonString.length}');
      final List<dynamic> jsonList = jsonDecode(jsonString);
      debugPrint('Parsed JSON list length: ${jsonList.length}');

      _countries = jsonList
          .map((json) => Country.fromJson(json))
          .where((c) => c.alpha2.isNotEmpty)
          .toList();
      _countriesByAlpha2 = {
        for (final country in _countries!) country.alpha2: country
      };

      _addGermanNames();

      debugPrint('Loaded ${_countries!.length} countries');
      return _countries!;
    } catch (e, stackTrace) {
      debugPrint('Error loading countries: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  void _addGermanNames() {
    final germanNames = <String, String>{
      'DE': 'Deutschland',
      'AT': 'Österreich',
      'CH': 'Schweiz',
      'FR': 'Frankreich',
      'IT': 'Italien',
      'ES': 'Spanien',
      'NL': 'Niederlande',
      'BE': 'Belgien',
      'PL': 'Polen',
      'CZ': 'Tschechien',
      'GB': 'Vereinigtes Königreich',
      'US': 'Vereinigte Staaten',
      'CA': 'Kanada',
      'AU': 'Australien',
      'JP': 'Japan',
      'CN': 'China',
      'IN': 'Indien',
      'BR': 'Brasilien',
      'RU': 'Russland',
      'MX': 'Mexiko',
      'KR': 'Südkorea',
      'TR': 'Türkei',
      'SA': 'Saudi-Arabien',
      'ZA': 'Südafrika',
      'AR': 'Argentinien',
      'SE': 'Schweden',
      'NO': 'Norwegen',
      'DK': 'Dänemark',
      'FI': 'Finnland',
      'IE': 'Irland',
      'PT': 'Portugal',
      'GR': 'Griechenland',
      'HU': 'Ungarn',
      'RO': 'Rumänien',
      'BG': 'Bulgarien',
      'HR': 'Kroatien',
      'SI': 'Slowenien',
      'SK': 'Slowakei',
      'LT': 'Litauen',
      'LV': 'Lettland',
      'EE': 'Estland',
      'MT': 'Malta',
      'CY': 'Zypern',
      'LU': 'Luxemburg',
      'IS': 'Island',
      'LI': 'Liechtenstein',
      'MC': 'Monaco',
      'SM': 'San Marino',
      'VA': 'Vatikanstadt',
      'AD': 'Andorra',
    };

    for (final country in _countries!) {
      if (germanNames.containsKey(country.alpha2)) {
        // We need to update the country with German name
        // Since Country is immutable, we'd need a different approach
        // For now, we'll use a separate map
      }
    }
  }

  Country? getByAlpha2(String alpha2) {
    return _countriesByAlpha2?[alpha2.toUpperCase()];
  }

  String getLocalizedName(String alpha2, String locale) {
    final country = getByAlpha2(alpha2);
    if (country == null) return alpha2.toUpperCase();

    final germanNames = <String, String>{
      'DE': 'Deutschland',
      'AT': 'Österreich',
      'CH': 'Schweiz',
      'FR': 'Frankreich',
      'IT': 'Italien',
      'ES': 'Spanien',
      'NL': 'Niederlande',
      'BE': 'Belgien',
      'PL': 'Polen',
      'CZ': 'Tschechien',
      'GB': 'Vereinigtes Königreich',
      'US': 'Vereinigte Staaten',
      'CA': 'Kanada',
      'AU': 'Australien',
      'JP': 'Japan',
      'CN': 'China',
      'IN': 'Indien',
      'BR': 'Brasilien',
      'RU': 'Russland',
      'MX': 'Mexiko',
      'KR': 'Südkorea',
      'TR': 'Türkei',
      'SA': 'Saudi-Arabien',
      'ZA': 'Südafrika',
      'AR': 'Argentinien',
      'SE': 'Schweden',
      'NO': 'Norwegen',
      'DK': 'Dänemark',
      'FI': 'Finnland',
      'IE': 'Irland',
      'PT': 'Portugal',
      'GR': 'Griechenland',
      'HU': 'Ungarn',
      'RO': 'Rumänien',
      'BG': 'Bulgarien',
      'HR': 'Kroatien',
      'SI': 'Slowenien',
      'SK': 'Slowakei',
      'LT': 'Litauen',
      'LV': 'Lettland',
      'EE': 'Estland',
      'MT': 'Malta',
      'CY': 'Zypern',
      'LU': 'Luxemburg',
      'IS': 'Island',
      'LI': 'Liechtenstein',
      'MC': 'Monaco',
      'SM': 'San Marino',
      'VA': 'Vatikanstadt',
      'AD': 'Andorra',
    };

    if (locale == 'de' && germanNames.containsKey(alpha2.toUpperCase())) {
      return germanNames[alpha2.toUpperCase()]!;
    }
    return country.nameEn;
  }

  List<Country> getAll() {
    return _countries ?? [];
  }
}