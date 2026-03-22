import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/user.dart';

class TaskFormResult {
  final String title;
  final int userId;
  final bool completed;

  const TaskFormResult({
    required this.title,
    required this.userId,
    required this.completed,
  });
}

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  final List<User> users;

  const TaskFormScreen({
    super.key,
    this.task,
    required this.users,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late int _selectedUserId;
  late bool _completed;

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _selectedUserId = widget.task?.userId ?? widget.users.first.id;
    _completed = widget.task?.completed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      TaskFormResult(
        title: _titleController.text.trim(),
        userId: _selectedUserId,
        completed: _completed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Редагування задачі' : 'Нова задача'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Назва задачі',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введіть назву задачі';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _selectedUserId,
                decoration: const InputDecoration(
                  labelText: 'Користувач',
                  border: OutlineInputBorder(),
                ),
                items: widget.users
                    .map(
                      (user) => DropdownMenuItem<int>(
                        value: user.id,
                        child: Text(user.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedUserId = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _completed,
                title: const Text('Виконано'),
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() {
                    _completed = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'Зберегти' : 'Додати'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}