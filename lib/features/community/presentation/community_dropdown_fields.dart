import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dropdown_search/dropdown_search.dart';

import '../../../../core/country_service.dart';

final countryServiceProvider = Provider<CountryService>((ref) => CountryService());

class CountryDropdownField extends ConsumerWidget {
  const CountryDropdownField({
    super.key,
    required this.label,
    this.initialValue,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final String? initialValue;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryService = ref.watch(countryServiceProvider);
    final locale = Localizations.localeOf(context).languageCode;

    return FutureBuilder<List<Country>>(
      future: countryService.loadCountries(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return DropdownButtonFormField<String>(
            items: const [],
            onChanged: null,
            decoration: InputDecoration(
              labelText: 'Loading...',
              hintText: 'Loading countries...',
            ),
          );
        }

        final countries = snapshot.data!;
        final sortedCountries = [...countries]..sort((a, b) =>
            a.getLocalizedName(locale).compareTo(b.getLocalizedName(locale)));

        final items = sortedCountries.map((c) => c.alpha2).toList();

        return DropdownSearch<String>(
          validator: validator,
          selectedItem: initialValue,
          items: items,
          itemAsString: (item) {
            final country = countryService.getByAlpha2(item);
            return country?.getLocalizedName(locale) ?? item;
          },
          dropdownDecoratorProps: DropDownDecoratorProps(
            dropdownSearchDecoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          ),
          popupProps: PopupProps.menu(
            showSearchBox: true,
            itemBuilder: (context, item, isSelected) {
              final country = countryService.getByAlpha2(item);
              return ListTile(
                title: Text(country?.getLocalizedName(locale) ?? item),
                subtitle: Text(item),
                selected: isSelected,
              );
            },
          ),
          filterFn: (item, filter) {
            final country = countryService.getByAlpha2(item);
            final name = country?.getLocalizedName(locale) ?? item;
            return name.toLowerCase().contains(filter.toLowerCase()) ||
                item.toLowerCase().contains(filter.toLowerCase());
          },
          onChanged: onChanged,
        );
      },
    );
  }
}

class RegionDropdownField extends ConsumerWidget {
  const RegionDropdownField({
    super.key,
    required this.countryCode,
    required this.label,
    this.initialValue,
    required this.onChanged,
    this.validator,
  });

  final String countryCode;
  final String label;
  final String? initialValue;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryService = ref.watch(countryServiceProvider);

    return FutureBuilder<List<Country>>(
      future: countryService.loadCountries(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return DropdownButtonFormField<String>(
            items: const [],
            onChanged: null,
            decoration: InputDecoration(
              labelText: 'Loading...',
              hintText: 'Loading regions...',
            ),
          );
        }

        final country = countryService.getByAlpha2(countryCode);
        if (country == null) {
          return DropdownButtonFormField<String>(
            items: const [],
            onChanged: null,
            decoration: InputDecoration(
              labelText: label,
              hintText: 'No region data for this country',
            ),
          );
        }

        final subRegions = country.subRegion
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

        return DropdownSearch<String>(
          validator: validator,
          selectedItem: initialValue,
          items: subRegions,
          dropdownDecoratorProps: DropDownDecoratorProps(
            dropdownSearchDecoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          ),
          popupProps: PopupProps.menu(
            showSearchBox: true,
          ),
          onChanged: onChanged,
        );
      },
    );
  }
}