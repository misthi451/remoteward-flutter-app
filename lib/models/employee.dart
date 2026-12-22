import 'package:equatable/equatable.dart';

/// Employee/lead record stored in SQLite, exportable to CSV.
class Employee extends Equatable {
  final int? id;
  final String name, email, phone, department;
  final double salary;
  final DateTime joinedAt;
  const Employee({this.id, required this.name, required this.email,
    required this.phone, required this.department, required this.salary,
    required this.joinedAt});

  Map<String, Object?> toDb() => {if (id != null) 'id': id, 'name': name,
      'email': email, 'phone': phone, 'department': department,
      'salary': salary, 'joined_at': joinedAt.toIso8601String()};

  factory Employee.fromDb(Map<String, Object?> r) => Employee(
      id: r['id'] as int?, name: r['name'] as String, email: r['email'] as String,
      phone: r['phone'] as String, department: r['department'] as String,
      salary: (r['salary'] as num).toDouble(),
      joinedAt: DateTime.parse(r['joined_at'] as String));

  List<dynamic> toCsvRow() => [id ?? '', name, email, phone, department, salary,
      joinedAt.toIso8601String().split('T').first];

  factory Employee.fromCsvRow(List<dynamic> r) => Employee(
      name: '${r[1]}', email: '${r[2]}', phone: '${r[3]}', department: '${r[4]}',
      salary: double.tryParse('${r[5]}') ?? 0,
      joinedAt: DateTime.tryParse('${r[6]}') ?? DateTime.now());

  static const csvHeader = ['id', 'name', 'email', 'phone', 'department', 'salary', 'joined_at'];

  Employee copyWith({int? id}) => Employee(id: id ?? this.id, name: name, email: email,
      phone: phone, department: department, salary: salary, joinedAt: joinedAt);

  @override List<Object?> get props => [id, name, email, phone, department, salary, joinedAt];
}
