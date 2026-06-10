import 'package:flutter/material.dart';
import '../services/task_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() =>
      _AddTaskScreenState();
}

class _AddTaskScreenState
    extends State<AddTaskScreen> {

  final TextEditingController
      titleController =
      TextEditingController();

  final TextEditingController
    descriptionController =
    TextEditingController();

  String selectedPriority =
    "Medium";

  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Add Task",
        ),
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [

            TextField(
              controller:
                  titleController,

              decoration:
                  const InputDecoration(
                labelText:
                    "Task Title",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),
            TextField(
            controller:
                descriptionController,

            decoration:
                const InputDecoration(
              labelText:
                  "Description",
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          DropdownButtonFormField<String>(
            value: selectedPriority,

            items: const [
              DropdownMenuItem(
                value: "Low",
                child: Text("Low"),
              ),

              DropdownMenuItem(
                value: "Medium",
                child: Text("Medium"),
              ),

              DropdownMenuItem(
                value: "High",
                child: Text("High"),
              ),
            ],

            onChanged: (value) {

              setState(() {

                selectedPriority =
                    value!;
              });
            },

            decoration:
                const InputDecoration(
              labelText:
                  "Priority",
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 20,
          ),
          

          SizedBox(
            width: double.infinity,

            child: ElevatedButton(
              onPressed: () async {

                final pickedDate =
                    await showDatePicker(
                  context: context,

                  firstDate:
                      DateTime.now(),

                  lastDate:
                      DateTime(2030),

                  initialDate:
                      DateTime.now(),
                );

                if (pickedDate != null) {

                  setState(() {

                    selectedDate =
                        pickedDate;
                  });
                }
              },
              child: Text(
                selectedDate == null
                    ? "Select Due Date"
                    : selectedDate!
                        .toString()
                        .split(" ")[0],
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          SizedBox(
              width:
                  double.infinity,

              child:
                  ElevatedButton(
                onPressed: () async {

                    if (titleController.text.isEmpty) {
                        return;
                    }

                    try {

                        await TaskService().createTask(
                        titleController.text,
                        descriptionController.text,
                        selectedPriority,
                        selectedDate,
                        );

                        if (context.mounted) {

                        Navigator.pop(
                            context,
                            true,
                        );
                        }

                    } catch (e) {

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                        SnackBar(
                            content: Text(
                            e.toString(),
                            ),
                        ),
                        );
                    }
                    },

                child: const Text(
                  "Create Task",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}