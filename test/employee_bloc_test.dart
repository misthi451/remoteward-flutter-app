import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward_flutter_app/bloc/employee_bloc.dart';
import 'package:remoteward_flutter_app/db/app_database.dart';
import 'package:remoteward_flutter_app/models/employee.dart';

class MockDb extends Mock implements AppDatabase {}

void main() {
  late MockDb db;
  final sample = Employee(id: 1, name: 'Misthi Jain', email: 'm@example.com',
      phone: '999', department: 'Engineering', salary: 50000,
      joinedAt: DateTime(2026, 1, 1));

  setUp(() {
    db = MockDb();
    when(() => db.all(query: any(named: 'query'))).thenAnswer((_) async => [sample]);
  });

  blocTest<EmployeeBloc, EmployeeState>(
    'LoadEmployees emits Loading then Loaded',
    build: () => EmployeeBloc(db),
    act: (bloc) => bloc.add(LoadEmployees()),
    expect: () => [isA<EmployeeLoading>(), isA<EmployeeLoaded>()],
  );

  blocTest<EmployeeBloc, EmployeeState>(
    'AddEmployee inserts and reloads with message',
    build: () {
      when(() => db.insert(any())).thenAnswer((_) async => sample);
      return EmployeeBloc(db);
    },
    act: (bloc) => bloc.add(AddEmployee(sample)),
    expect: () => [predicate<EmployeeState>(
        (s) => s is EmployeeLoaded && s.message == 'Employee added')],
  );

  blocTest<EmployeeBloc, EmployeeState>(
    'DeleteEmployee removes and reloads',
    build: () {
      when(() => db.delete(any())).thenAnswer((_) async {});
      return EmployeeBloc(db);
    },
    act: (bloc) => bloc.add(DeleteEmployee(1)),
    verify: (_) => verify(() => db.delete(1)).called(1),
  );
}
