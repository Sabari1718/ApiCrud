import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Listcrud extends StatefulWidget {
  const Listcrud({super.key});

  @override
  State<Listcrud> createState() => _ListcrudState();
}

class _ListcrudState extends State<Listcrud> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  List<Task> items = [];
  String? editingId;

  final String baseUrl = "https://jsonplaceholder.typicode.com/todos";

  @override
  void initState() {
    super.initState();
    fetchdata();
  }

  Future<void> fetchdata() async {
    print("Fetching data from API...");
    final res = await http.get(Uri.parse(baseUrl));

    print("Status Code: ${res.statusCode}");
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      print("Data fetched: ${data.take(3).toList()}");
      setState(() {
        items = data.take(10).map((e) => Task.fromJson(e)).toList();
      });
    } else {
      print("Failed to fetch data: ${res.body}");
    }
  }

  void showSnack(String message, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> createTask() async {
    if (titleController.text.isEmpty) {
      showSnack("Please enter title", color: Colors.red);
      return;
    }

    print("Creating Task: ${titleController.text}");
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": titleController.text,
        "description": descController.text,
        "userId": 1
      }),
    );

    print("Create Response: ${res.statusCode} - ${res.body}");

    if (res.statusCode == 201) {
      setState(() {
        items.add(Task(
          id: items.length + 1,
          title: titleController.text,
          description: descController.text,
        ));
      });
      showSnack("Task Created Successfully!");
      titleController.clear();
      descController.clear();
    } else {
      showSnack("Failed to Create Task", color: Colors.red);
    }
  }

  Future<void> updateTask() async {
    if (editingId == null) return;

    final id = int.parse(editingId!);
    print("Updating Task ID: $id");

    final res = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": titleController.text,
        "description": descController.text,
        "userId": 1
      }),
    );

    print("Update Response: ${res.statusCode} - ${res.body}");

    if (res.statusCode == 200) {
      setState(() {
        final index = items.indexWhere((t) => t.id == id);
        if (index != -1) {
          items[index] = Task(
            id: id,
            title: titleController.text,
            description: descController.text,
          );
        }
      });
      showSnack("Task Updated Successfully!");
      titleController.clear();
      descController.clear();
      editingId = null;
    } else {
      showSnack("Failed to Update Task", color: Colors.red);
    }
  }

  Future<void> deleteTask(String id) async {
    print("Deleting Task ID: $id");
    final res = await http.delete(Uri.parse("$baseUrl/$id"));

    print("Delete Response: ${res.statusCode} - ${res.body}");

    if (res.statusCode == 200) {
      setState(() {
        items.removeWhere((t) => t.id.toString() == id);
      });
      showSnack("Task Deleted Successfully!");
    } else {
      showSnack("Failed to Delete Task", color: Colors.red);
    }
  }

  void editItem(Task task) {
    print("Editing Task: ${task.id}");
    setState(() {
      titleController.text = task.title;
      descController.text = task.description ?? '';
      editingId = task.id.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task List CRUD")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: editingId == null ? createTask : updateTask,
              child: Text(editingId == null ? "Create Task" : "Update Task"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text("No tasks found"))
                  : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final task = items[index];
                  return Card(
                    child: ListTile(
                      title: Text(task.title),
                      subtitle: Text(task.description ?? 'No description'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => editItem(task),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            onPressed: () =>
                                deleteTask(task.id.toString()),
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

class Task {
  final int id;
  final String title;
  final String? description;

  Task({required this.id, required this.title, this.description});

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json["id"],
      title: json["title"],
      description: json["description"],
    );
  }
}
