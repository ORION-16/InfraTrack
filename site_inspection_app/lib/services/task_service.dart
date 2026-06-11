import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskService {

          Future<List<Task>> fetchTasks() async {
            print("FETCHING TASKS...");

            final prefs =
                await SharedPreferences.getInstance();

            final token =
                prefs.getString('jwt_token');

            final response = await http.get(
              Uri.parse(
                'http://localhost:8000/api/tasks',
              ),
                headers: {
                  'Authorization':
                  'Bearer $token',
                },
            );
            print(response.statusCode);
            if (response.statusCode == 200) {

              List data = jsonDecode(response.body);

              return data
                  .map(
                    (item) => Task.fromJson(item),
                  )
                  .toList();

            } else {

              throw Exception(
                'Failed to load tasks',
              );
            }
          }

          Future<void> createTask(
            String title,
            String description,
            String priority,
            DateTime? dueDate,
          ) async {

            final prefs =
                await SharedPreferences.getInstance();

            final token =
                prefs.getString('jwt_token');

            final response = await http.post(
              Uri.parse(
                'http://localhost:8000/api/tasks',
              ),

              headers: {
                'Content-Type':
                    'application/json',
                'Authorization':
                  'Bearer $token',

              },

              body: jsonEncode({
                'title': title,
                'description': description,
                'priority': priority,
                'dueDate': dueDate?.toIso8601String(),
                
              }),
            );

            if (response.statusCode != 201) {
              throw Exception(
                'Failed to create task',
              );
            }
          }
        Future<void> markTaskComplete(
          String id,
        ) async {
          
          final prefs =
              await SharedPreferences.getInstance();

          final token =
              prefs.getString('jwt_token');

          final response =
              await http.patch(

            Uri.parse(
              'http://localhost:8000/api/tasks/$id',
            ),

            headers: {
              'Content-Type':
                  'application/json',
              'Authorization':
                  'Bearer $token',
            },

            body: jsonEncode({
              'completed': true,
            }),
          );

          if (response.statusCode != 200) {

            throw Exception(
              'Failed to update task',
            );
          }
        }
        Future<void> updateTaskPhoto(
            String taskId,
            String imagePath,
          ) async {

            await http.patch(
              Uri.parse(
                'http://localhost:8000/api/tasks/$taskId/photo',
              ),

              headers: {
                'Content-Type':
                    'application/json',
              },

              body: jsonEncode({
                'imagePath':
                    imagePath,
              }),
            );
          }
          Future<String> uploadImage(
            String imagePath,
          ) async {

            var request =
                http.MultipartRequest(
              'POST',
              Uri.parse(
                'http://localhost:8000/api/upload',
              ),
            );

            request.files.add(
              await http.MultipartFile
                  .fromPath(
                'image',
                imagePath,
              ),
            );

            final response =
                await request.send();

            final responseBody =
                await response.stream.bytesToString();

            final data =
                jsonDecode(responseBody);

            return data['imageUrl'];
          }
          Future<void> updateTask(
  String id,
  String title,
  String description,
  String priority,
  DateTime? dueDate,
) async {

  final prefs =
      await SharedPreferences.getInstance();

  final token =
      prefs.getString('jwt_token');

  final response =
      await http.patch(

    Uri.parse(
      'http://localhost:8000/api/tasks/$id',
    ),

    headers: {
      'Content-Type':
          'application/json',
      'Authorization':
          'Bearer $token',
    },

    body: jsonEncode({
      'title': title,
      'description': description,
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
    }),
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Failed to update task',
    );
  }
}
          Future<void> deleteTask(
  String taskId,
) async {

  final prefs =
      await SharedPreferences.getInstance();

  final token =
      prefs.getString('jwt_token');

  final response =
      await http.delete(

    Uri.parse(
      'http://localhost:8000/api/tasks/$taskId',
    ),
    headers: {
      'Authorization':
          'Bearer $token',
    },
  );

  if (response.statusCode != 200) {

    throw Exception(
      'Failed to delete task',
    );
  }
}

}