import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UpdateTodoPage extends StatefulWidget {
  const UpdateTodoPage({super.key});

  @override
  State<UpdateTodoPage> createState() => _UpdateTodoPageState();
}

class _UpdateTodoPageState extends State<UpdateTodoPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _dateCreateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();

  String _selectedPriority = 'Medium';
  String _documentId = '';
  bool _isInitialized = false;
  bool _isUpdating = false;

  final List<String> _priorities = ['High', 'Medium', 'Low'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _documentId = args['documentId'] ?? '';
        _descController.text = args['desc_task'] ?? '';
        _dateCreateController.text = args['date_create'] ?? '';
        _dueDateController.text = args['due_date'] ?? '';
        final incomingPriority = args['priority'] ?? 'Medium';
        _selectedPriority = _priorities.contains(incomingPriority)
            ? incomingPriority
            : 'Medium';
      }
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _dateCreateController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    DateTime initialDate = now;
    if (controller.text.isNotEmpty) {
      final parsed = DateTime.tryParse(controller.text);
      if (parsed != null) initialDate = parsed;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF6F35A5)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        controller.text = _formatDate(picked);
      });
    }
  }

  Future<void> _updateTodo() async {
    if (!_formKey.currentState!.validate()) return;
    if (_documentId.isEmpty) return;

    setState(() => _isUpdating = true);
    try {
      await FirebaseFirestore.instance
          .collection('todo')
          .doc(_documentId)
          .update({
            'desc_task': _descController.text.trim(),
            'date_create': _dateCreateController.text.trim(),
            'due_date': _dueDateController.text.trim(),
            'priority': _selectedPriority,
          });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('To-Do berhasil diperbarui di Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui data: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF6F35A5)),
      prefixIcon: Icon(icon, color: const Color(0xFF6F35A5)),
      filled: true,
      fillColor: const Color(0xFFF6DBFA).withOpacity(0.45),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0)),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFF6F35A5), width: 1.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFF6F35A5), width: 2.0),
        borderRadius: BorderRadius.circular(16.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Update To-Do',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _descController,
                decoration: _fieldDecoration(
                  label: 'Task Description',
                  icon: Icons.task_alt,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task description wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _dateCreateController,
                readOnly: true,
                onTap: () => _pickDate(_dateCreateController),
                decoration: _fieldDecoration(
                  label: 'Date Create',
                  icon: Icons.calendar_today,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Date create wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _dueDateController,
                readOnly: true,
                onTap: () => _pickDate(_dueDateController),
                decoration: _fieldDecoration(
                  label: 'Due Date',
                  icon: Icons.event,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Due date wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: _fieldDecoration(
                  label: 'Priority',
                  icon: Icons.flag,
                ),
                items: _priorities
                    .map(
                      (priority) => DropdownMenuItem<String>(
                        value: priority,
                        child: Text(priority),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriority = value);
                  }
                },
              ),
              const SizedBox(height: 28.0),
              _isUpdating
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6F35A5),
                      ),
                    )
                  : SizedBox(
                      height: 48.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6F35A5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                        ),
                        onPressed: _updateTodo,
                        child: const Text(
                          'Update To-Do',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
