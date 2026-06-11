import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';
import 'login_screen.dart';



class DashboardScreen extends StatefulWidget {
  final String email;

  const DashboardScreen({
    super.key,
    required this.email,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Task>> futureTasks;
  int totalTasks = 0;
  int completedTasks = 0;
  int pendingTasks = 0;

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';
  String selectedPriority = 'All';

  @override
  void initState() {
    super.initState();
    futureTasks = TaskService().fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs =
                  await SharedPreferences.getInstance();

              await prefs.clear();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
          onPressed: () async {

            final result =
                await Navigator.push(
              context,

              MaterialPageRoute(
                builder: (context) =>
                    const AddTaskScreen(),
              ),
            );

            if (result == true) {

              setState(() {

                futureTasks =
                    TaskService()
                        .fetchTasks();
              });
            }
          },
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome ${widget.email}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Tasks: $totalTasks'),
                    Text('Completed: $completedTasks'),
                    Text('Pending: $pendingTasks'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),

            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'All',
                  'High',
                  'Medium',
                  'Low',
                ].map((priority) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(priority),
                      selected: selectedPriority == priority,
                      onSelected: (_) {
                        setState(() {
                          selectedPriority = priority;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Today's Tasks",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<Task>>(
                future: futureTasks,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        snapshot.error.toString(),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text("No tasks found"),
                    );
                  }

                  final tasks = snapshot.data!;

                  final filteredTasks = tasks.where((task) {
                    final matchesSearch =
                        task.title
                            .toLowerCase()
                            .contains(searchQuery) ||
                        task.description
                            .toLowerCase()
                            .contains(searchQuery);

                    final matchesPriority =
                        selectedPriority == 'All' ||
                        task.priority.toLowerCase() ==
                            selectedPriority.toLowerCase();

                    return matchesSearch && matchesPriority;
                  }).toList();

                  totalTasks = tasks.length;

                  completedTasks = tasks
                      .where((task) => task.completed)
                      .length;

                  pendingTasks = tasks
                      .where((task) => !task.completed)
                      .length;

                  return ListView.builder(
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      return Card(
                        child: ListTile(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TaskDetailScreen(
                                  task: task,
                                ),
                              ),
                            );

                            if (result == true) {
                              setState(() {
                                futureTasks = TaskService().fetchTasks();
                              });
                            }
                          },
                          title: Text(task.title),
                          subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Text(
                                  task.description,
                                ),

                                Text(
                                  "Priority: ${task.priority}",
                                ),
                                Text(
                                  task.dueDate == null
                                      ? 'No Due Date'
                                      : 'Due: ${task.dueDate!.toString().split(" ")[0]}',
                                ),
                                Text(
                                  task.completed
                                      ? "Completed"
                                      : "Pending",
                                ),
                              ],
                            ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
