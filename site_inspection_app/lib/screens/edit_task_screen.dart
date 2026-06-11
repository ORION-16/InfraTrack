

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;

  const EditTaskScreen({
    super.key,
    required this.task,
  });

  @override
  State<EditTaskScreen> createState() =>
      _EditTaskScreenState();
}

class _EditTaskScreenState
    extends State<EditTaskScreen> {

  late TextEditingController titleController;
  late TextEditingController descriptionController;

  late String selectedPriority;

  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(
      text: widget.task.title,
    );

    descriptionController =
        TextEditingController(
      text: widget.task.description,
    );

    selectedPriority =
        widget.task.priority;

    selectedDate =
        widget.task.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Task',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              TextField(
                controller:
                    titleController,
                decoration:
                    const InputDecoration(
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller:
                    descriptionController,
                maxLines: 4,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Description',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedPriority,
                items: const [
                  DropdownMenuItem(
                    value: 'High',
                    child: Text('High'),
                  ),
                  DropdownMenuItem(
                    value: 'Medium',
                    child: Text('Medium'),
                  ),
                  DropdownMenuItem(
                    value: 'Low',
                    child: Text('Low'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedPriority = value!;
                  });
                },
                decoration:
                    const InputDecoration(
                  labelText:
                      'Priority',
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  selectedDate == null
                      ? 'Select Due Date'
                      : selectedDate!
                          .toString()
                          .split(' ')[0],
                ),
                trailing: const Icon(
                  Icons.calendar_today,
                ),
                onTap: () async {
                  final pickedDate =
                      await showDatePicker(
                    context: context,
                    initialDate:
                        selectedDate ??
                            DateTime.now(),
                    firstDate:
                        DateTime.now(),
                    lastDate:
                        DateTime(2100),
                  );

                  if (pickedDate != null) {
                    setState(() {
                      selectedDate =
                          pickedDate;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await TaskService()
                        .updateTask(
                      widget.task.id,
                      titleController.text,
                      descriptionController.text,
                      selectedPriority,
                      selectedDate,
                    );

                    if (mounted) {
                      Navigator.pop(
                        context,
                        true,
                      );
                    }
                  },
                  child: const Text(
                    'SAVE CHANGES',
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