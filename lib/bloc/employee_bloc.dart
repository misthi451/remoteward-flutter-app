import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../db/app_database.dart';
import '../models/employee.dart';
import '../services/csv_service.dart';

// ---- Events ----
sealed class EmployeeEvent extends Equatable {
  @override List<Object?> get props => [];
}
class LoadEmployees extends EmployeeEvent { final String query; LoadEmployees([this.query = '']);
  @override List<Object?> get props => [query]; }
class AddEmployee extends EmployeeEvent { final Employee employee; AddEmployee(this.employee);
  @override List<Object?> get props => [employee]; }
class UpdateEmployee extends EmployeeEvent { final Employee employee; UpdateEmployee(this.employee);
  @override List<Object?> get props => [employee]; }
class DeleteEmployee extends EmployeeEvent { final int id; DeleteEmployee(this.id);
  @override List<Object?> get props => [id]; }
class ImportCsv extends EmployeeEvent { final List<int> bytes; ImportCsv(this.bytes);
  @override List<Object?> get props => [bytes.length]; }

// ---- States ----
sealed class EmployeeState extends Equatable {
  @override List<Object?> get props => [];
}
class EmployeeLoading extends EmployeeState {}
class EmployeeLoaded extends EmployeeState {
  final List<Employee> employees; final String? message;
  EmployeeLoaded(this.employees, {this.message});
  @override List<Object?> get props => [employees, message];
}
class EmployeeError extends EmployeeState {
  final String message; EmployeeError(this.message);
  @override List<Object?> get props => [message];
}

/// BLoC: UI sends events, BLoC talks to SQLite/CSV, emits states.
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final AppDatabase _db;
  final CsvService _csv;
  EmployeeBloc(this._db, [CsvService? csv]) : _csv = csv ?? CsvService(),
        super(EmployeeLoading()) {
    on<LoadEmployees>((e, emit) async {
      emit(EmployeeLoading());
      try { emit(EmployeeLoaded(await _db.all(query: e.query))); }
      catch (err) { emit(EmployeeError('$err')); }
    });
    on<AddEmployee>((e, emit) async {
      await _db.insert(e.employee);
      emit(EmployeeLoaded(await _db.all(), message: 'Employee added'));
    });
    on<UpdateEmployee>((e, emit) async {
      await _db.update(e.employee);
      emit(EmployeeLoaded(await _db.all(), message: 'Employee updated'));
    });
    on<DeleteEmployee>((e, emit) async {
      await _db.delete(e.id);
      emit(EmployeeLoaded(await _db.all(), message: 'Employee deleted'));
    });
    on<ImportCsv>((e, emit) async {
      try {
        final imported = _csv.parseCsvBytes(e.bytes);
        final count = await _db.insertAll(imported);
        emit(EmployeeLoaded(await _db.all(), message: 'Imported $count employees'));
      } catch (err) { emit(EmployeeError('CSV import failed: $err')); }
    });
  }

  /// Export current employees to a CSV file path (for share sheet).
  Future<String> exportCsv() async {
    final file = await _csv.exportToFile(await _db.all());
    return file.path;
  }
}
