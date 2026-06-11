import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'edit_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {

  final Task task;

  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailScreen> createState() =>
      _TaskDetailScreenState();
}

class _TaskDetailScreenState
    extends State<TaskDetailScreen> {

  File? selectedImage;
  String? imageUrl;

  @override
  void initState() {
    super.initState();

    if (widget.task.imagePath.isNotEmpty) {
        if (widget.task.imagePath
          .startsWith("http")) {
        imageUrl =
            widget.task.imagePath;
      } else {
        selectedImage = File(
          widget.task.imagePath,
        );
      }
}
  }
  
Future<void> pickImage() async {

  print("PHOTO BUTTON CLICKED");

  try {

    final pickedFile =
      await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    print("AFTER PICKER");
    print(pickedFile);

    if (pickedFile != null) {

      final imageUrl =
          await TaskService()
              .uploadImage(
        pickedFile.path,
      );

      await TaskService()
          .updateTaskPhoto(
        widget.task.id,
        imageUrl,
      );

      setState(() {
        this.imageUrl = imageUrl;

        selectedImage =
            File(pickedFile.path);
      });
    }

  } catch (e) {

    print("ERROR:");
    print(e);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditTaskScreen(
                    task: widget.task,
                  ),
                ),
              );

              if (result == true && mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final shouldDelete =
                  await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text(
                      'Delete Task',
                    ),
                    content: const Text(
                      'Are you sure?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            false,
                          );
                        },
                        child: const Text(
                          'Cancel',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            true,
                          );
                        },
                        child: const Text(
                          'Delete',
                        ),
                      ),
                    ],
                  );
                },
              );

              if (shouldDelete == true) {
                await TaskService()
                    .deleteTask(
                  widget.task.id,
                );

                if (mounted) {
                  Navigator.pop(
                    context,
                    true,
                  );
                }
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                widget.task.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                widget.task.description.isEmpty
                    ? 'No description provided'
                    : widget.task.description,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Priority: ${widget.task.priority}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                widget.task.dueDate == null
                    ? 'No Due Date'
                    : 'Due: ${widget.task.dueDate!.toString().split(" ")[0]}',
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),

              Text(
                widget.task.completed ? 'Status: Completed' : 'Status: Pending',
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
              const SizedBox(
                height: 20,
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: pickImage,

                  child: const Text(
                    "Select Photo",
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else if (selectedImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    selectedImage!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

              

              const SizedBox(
                height: 20,
              ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await TaskService().markTaskComplete(
                        widget.task.id,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Task marked complete',
                            ),
                          ),
                        );

                        Navigator.pop(
                          context,
                          true,
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString(),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    "Mark As Completed",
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
