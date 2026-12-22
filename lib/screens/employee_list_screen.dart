import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/employee_bloc.dart';
import 'add_employee_screen.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  Future<void> _importCsv(BuildContext context) async {
    final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['csv'], withData: true);
    final bytes = picked?.files.single.bytes;
    if (bytes != null && context.mounted) {
      context.read<EmployeeBloc>().add(ImportCsv(bytes));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Employees'), actions: [
          IconButton(icon: const Icon(Icons.upload_file), tooltip: 'Import CSV',
              onPressed: () => _importCsv(context)),
          IconButton(icon: const Icon(Icons.download), tooltip: 'Export CSV',
              onPressed: () async {
                final path = await context.read<EmployeeBloc>().exportCsv();
                await Share.shareXFiles([XFile(path)], text: 'Employees CSV');
              }),
          IconButton(icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthBloc>().add(SignOutRequested())),
        ]),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddEmployeeScreen())),
          child: const Icon(Icons.add)),
        body: Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: TextField(
            decoration: const InputDecoration(hintText: 'Search name/department',
                prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
            onChanged: (q) => context.read<EmployeeBloc>().add(LoadEmployees(q)),
          )),
          Expanded(child: BlocConsumer<EmployeeBloc, EmployeeState>(
            listener: (_, state) {
              if (state is EmployeeLoaded && state.message != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message!)));
              }
              if (state is EmployeeError) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (_, state) => switch (state) {
              EmployeeLoading() => const Center(child: CircularProgressIndicator()),
              EmployeeError(:final message) => Center(child: Text(message)),
              EmployeeLoaded(:final employees) => employees.isEmpty
                  ? const Center(child: Text('No employees yet. Add or import CSV.'))
                  : ListView.builder(
                      itemCount: employees.length,
                      itemBuilder: (_, i) {
                        final e = employees[i];
                        return Dismissible(
                          key: ValueKey(e.id),
                          onDismissed: (_) => context
                              .read<EmployeeBloc>().add(DeleteEmployee(e.id!)),
                          background: Container(color: Colors.red),
                          child: ListTile(
                            leading: CircleAvatar(child: Text(e.name[0])),
                            title: Text(e.name),
                            subtitle: Text('${e.department} · ${e.email}'),
                            trailing: Text('₹${e.salary.toStringAsFixed(0)}'),
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => AddEmployeeScreen(employee: e))),
                          ),
                        );
                      }),
            },
          )),
        ]),
      );
}
