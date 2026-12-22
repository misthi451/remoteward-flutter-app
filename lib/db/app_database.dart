import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/employee.dart';

/// SQLite data layer (sqflite). All employee CRUD lives here.
class AppDatabase {
  Database? _db;
  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async => openDatabase(
        join(await getDatabasesPath(), 'remoteward.db'), version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE employees(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL, email TEXT NOT NULL UNIQUE, phone TEXT NOT NULL,
            department TEXT NOT NULL, salary REAL NOT NULL, joined_at TEXT NOT NULL)'''),
      );

  Future<List<Employee>> all({String query = ''}) async {
    final q = '%${query.toLowerCase()}%';
    final rows = await (await db).query('employees',
        where: query.isEmpty ? null : 'lower(name) LIKE ? OR lower(department) LIKE ?',
        whereArgs: query.isEmpty ? null : [q, q], orderBy: 'name ASC');
    return rows.map(Employee.fromDb).toList();
  }

  Future<Employee> insert(Employee e) async =>
      e.copyWith(id: await (await db).insert('employees', e.toDb(),
          conflictAlgorithm: ConflictAlgorithm.replace));

  Future<void> update(Employee e) async => (await db)
      .update('employees', e.toDb(), where: 'id=?', whereArgs: [e.id]);

  Future<void> delete(int id) async =>
      (await db).delete('employees', where: 'id=?', whereArgs: [id]);

  /// Bulk import (CSV) in one transaction.
  Future<int> insertAll(List<Employee> list) async {
    final database = await db;
    return database.transaction((txn) async {
      var count = 0;
      for (final e in list) {
        await txn.insert('employees', e.toDb(),
            conflictAlgorithm: ConflictAlgorithm.replace);
        count++;
      }
      return count;
    });
  }
}
