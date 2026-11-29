import 'dart:convert';

import 'package:flutter/services.dart';

class InterestCategory {
  const InterestCategory({
    required this.id,
    required this.labelEn,
    required this.labelDe,
    this.subcategories = const [],
  });

  final String id;
  final String labelEn;
  final String labelDe;
  final List<InterestCategory> subcategories;

  String getLocalizedName(String locale) => locale == 'de' ? labelDe : labelEn;

  factory InterestCategory.fromJson(Map<String, dynamic> json) {
    return InterestCategory(
      id: json['id'] as String,
      labelEn: json['labelEn'] as String,
      labelDe: json['labelDe'] as String,
      subcategories: (json['subcategories'] as List<dynamic>?)
          ?.map((e) => InterestCategory.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  List<String> allIds() => [
        id,
        ...subcategories.expand((c) => c.allIds()),
      ];
}

class InterestCategoryService {
  static final InterestCategoryService _instance =
      InterestCategoryService._internal();
  factory InterestCategoryService() => _instance;
  InterestCategoryService._internal();

  List<InterestCategory>? _categories;
  Map<String, InterestCategory>? _byId;

  Future<List<InterestCategory>> loadCategories() async {
    if (_categories != null) return _categories!;

    final jsonString =
        await rootBundle.loadString('assets/json/interest_categories.json');
    final List<dynamic> jsonList = jsonDecode(jsonString);

    _categories = jsonList
        .map((e) => InterestCategory.fromJson(e as Map<String, dynamic>))
        .toList();

    _byId = {};
    for (final c in _categories!) {
      for (final id in c.allIds()) {
        _byId![id] = c;
      }
    }

    return _categories!;
  }

  InterestCategory? getById(String id) => _byId?[id];

  List<InterestCategory> getAll() => _categories ?? [];

  Set<String> allIds() => _byId?.keys.toSet() ?? {};
}
