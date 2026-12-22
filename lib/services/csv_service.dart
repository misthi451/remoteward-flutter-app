import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/employee.dart';

/// CSV export (to a shareable file) and import (parse picked file bytes).
class CsvService {
  String employeesToCsv(List<Employee> list) =>
      const ListToCsvConverter().convert(
          [Employee.csvHeader, ...list.map((e) => e.toCsvRow())]);

  Future<File> exportToFile(List<Employee> list) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/employees_${DateTime.now().millisecondsSinceEpoch}.csv');
    return file.writeAsString(employeesToCsv(list));
  }

  List<Employee> parseCsv(String content) {
    final rows = const CsvToListConverter(eol: '\n').convert(content);
    if (rows.length <= 1) return [];
    // Skip header row; tolerate short/malformed rows.
    return rows.skip(1).where((r) => r.length >= 7).map(Employee.fromCsvRow).toList();
  }

  List<Employee> parseCsvBytes(List<int> bytes) => parseCsv(utf8.decode(bytes));
}
