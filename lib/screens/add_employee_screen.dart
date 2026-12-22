import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/employee_bloc.dart';
import '../models/employee.dart';

/// Add / edit employee form with validation.
class AddEmployeeScreen extends StatefulWidget {
  final Employee? employee;
  const AddEmployeeScreen({super.key, this.employee});
  @override State<AddEmployeeScreen> createState() => _State();
}

class _State extends State<AddEmployeeScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.employee?.name);
  late final _email = TextEditingController(text: widget.employee?.email);
  late final _phone = TextEditingController(text: widget.employee?.phone);
  late final _dept = TextEditingController(text: widget.employee?.department);
  late final _salary = TextEditingController(
      text: widget.employee?.salary.toStringAsFixed(0));

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _save() {
    if (!_form.currentState!.validate()) return;
    final employee = Employee(
        id: widget.employee?.id, name: _name.text.trim(), email: _email.text.trim(),
        phone: _phone.text.trim(), department: _dept.text.trim(),
        salary: double.parse(_salary.text.trim()),
        joinedAt: widget.employee?.joinedAt ?? DateTime.now());
    context.read<EmployeeBloc>().add(
        widget.employee == null ? AddEmployee(employee) : UpdateEmployee(employee));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.employee == null ? 'Add Employee' : 'Edit Employee')),
        body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Name'), validator: _required),
          TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v ?? '') ? null : 'Invalid email'),
          TextFormField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone, validator: _required),
          TextFormField(controller: _dept, decoration: const InputDecoration(labelText: 'Department'), validator: _required),
          TextFormField(controller: _salary, decoration: const InputDecoration(labelText: 'Salary (₹)'),
              keyboardType: TextInputType.number,
              validator: (v) => double.tryParse(v ?? '') == null ? 'Enter a number' : null),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ])),
      );
}
