import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward_flutter_app/models/employee.dart';
import 'package:remoteward_flutter_app/services/csv_service.dart';

void main() {
  final csv = CsvService();
  final sample = Employee(id: 1, name: 'Misthi Jain', email: 'm@example.com',
      phone: '999', department: 'Engineering', salary: 50000,
      joinedAt: DateTime(2026, 1, 1));

  test('export includes header and row', () {
    final out = csv.employeesToCsv([sample]);
    expect(out, contains('id,name,email,phone,department,salary,joined_at'));
    expect(out, contains('Misthi Jain'));
  });

  test('import parses exported CSV back (round-trip)', () {
    final parsed = csv.parseCsv(csv.employeesToCsv([sample]));
    expect(parsed.length, 1);
    expect(parsed.single.name, 'Misthi Jain');
    expect(parsed.single.salary, 50000);
  });

  test('import skips header-only / malformed rows', () {
    expect(csv.parseCsv('id,name,email,phone,department,salary,joined_at'), isEmpty);
  });
}
