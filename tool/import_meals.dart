// Converts the "Meals" tab of the FullFitness Meal Library sheet, exported
// as CSV, into assets/data/meals.json.
//
// Usage: dart run tool/import_meals.dart path/to/meals.csv
import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/import_meals.dart <meals.csv>');
    exit(64);
  }

  final source = File(args.first).readAsStringSync().replaceAll('\r\n', '\n');
  final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
      .convert(source);
  final header = rows.first.map((c) => c.toString().trim()).toList();

  int column(String name) {
    final index = header.indexOf(name);
    if (index < 0) throw StateError('Missing column "$name" in the CSV.');
    return index;
  }

  final meals = <Map<String, Object?>>[];
  for (final row in rows.skip(1)) {
    String cell(String name) {
      final i = column(name);
      return i < row.length ? row[i].toString().trim() : '';
    }

    final name = cell('Name');
    if (name.isEmpty) continue;

    meals.add({
      'id': _slug(name),
      'name': name,
      'level': _level(cell('Level')),
      'type': cell('Meal').toLowerCase(),
      'steps': _int(cell('Steps')),
      'minutes': _int(cell('Minutes')),
      'ingredientCount': _int(cell('Ingredients (#)')),
      'calories': _int(cell('Calories')),
      'protein': _int(cell('Protein (g)')),
      'carbs': _int(cell('Carbs (g)')),
      'fat': _int(cell('Fat (g)')),
      'tools': cell('Tools'),
      'ingredients': _lines(cell('Ingredients')),
      'instructions': _lines(cell('How to make')),
      'diet': cell('Diet').isEmpty
          ? <String>[]
          : cell('Diet').split(', ').map((d) => d.trim()).toList(),
      'contains': cell('Contains'),
    });
  }

  File('assets/data/meals.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(meals)}\n');
  stdout.writeln('Wrote ${meals.length} meals to assets/data/meals.json');
}

int _int(String value) => num.parse(value).round();

/// "1 · Grab & go" → 1, "Shake · any level" → null.
int? _level(String value) => int.tryParse(value.split(' ').first);

String _slug(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// Splits a multi-line cell and drops "- " and "1. " list markers.
List<String> _lines(String value) => value
    .split('\n')
    .map((line) => line.trim().replaceFirst(RegExp(r'^(-|\d+\.)\s*'), ''))
    .where((line) => line.isNotEmpty)
    .toList();
