import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'meal.dart';

/// Loads the bundled meal library. Regenerate the JSON from the
/// Meal Library sheet with `dart run tool/import_meals.dart meals.csv`.
final mealsProvider = FutureProvider<List<Meal>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/meals.json');
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((item) => Meal.fromJson(item as Map<String, dynamic>))
      .toList();
});
