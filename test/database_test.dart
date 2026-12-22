import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward_flutter_app/db/app_database.dart';
import 'package:remoteward_flutter_app/models/employee.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase db;
  setUp(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    db = AppDatabase();
  });

  Employee sample(String name) => Employee(name: name, email: '$name@example.com',
      phone: '999', department: 'Engineering', salary: 40000,
      joinedAt: DateTime(2026, 1, 1));

  test('insert + query + search + delete', () async {
    final saved = await db.insert(sample('misthi'));
    await db.insert(sample('asha'));
    expect((await db.all()).length, 2);
    expect((await db.all(query: 'misthi')).length, 1);
    await db.delete(saved.id!);
    expect((await db.all()).length, 1);
  });

  test('bulk import inserts all rows', () async {
    expect(await db.insertAll([sample('a'), sample('b'), sample('c')]), 3);
  });
}
