import 'dart:ffi';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:myapp/models/tasks.dart';
import 'package:myapp/services/task_service.dart';
import 'package:myapp/providers/task_provider.dart';

/// Home page screen 
class Home_Page extends StatefulWidget {
  const Home_Page({super.key});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {

  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load tasks 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // RDP logo on the left
            Expanded(child: Image.asset('assets/rdplogo.png', height: 80)),
            // App title text
            const Text(
              'Daily Planner',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontSize: 32,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Calendar view
                  TableCalendar(
                    calendarFormat: CalendarFormat.week,
                    focusedDay: DateTime.now(),
                    firstDay: DateTime(2025),
                    lastDay: DateTime(2026),
                  ),

                  // Task list section
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return Flexible(
                        child: buildTaskItem(
                          taskProvider.tasks,
                          taskProvider.removeTask,
                          taskProvider.updateTask,
                        ),
                      );
                    },
                  ),

                  // Add task section
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return buildAddTaskSection(nameController, () async {
                        // Add new task to Firestore
                        await taskProvider.addTask(nameController.text);
                        nameController.clear(); // Clear text field
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(), // Side drawer 
    );
  }
}

/// Build the section for adding tasks
Widget buildAddTaskSection(nameController, addTask) {
  return Container(
    decoration: const BoxDecoration(color: Colors.white),
    child: Row(
      children: [
        // Input field for task name
        Expanded(
          child: TextField(
            maxLength: 32,
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Add Task',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        // Button to add task
        ElevatedButton(
          onPressed: addTask, // Adds new task when pressed
          child: const Text('Add Task'),
        ),
      ],
    ),
  );
}

/// Widget that displays task list
Widget buildTaskItem(
  List<Task> tasks,
  Function(int) removeTasks,    // Function to the  remove task
  Function(int, bool) updateTask, // Function to update  the task status
) {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(), // Prevents nested scrolling
    itemCount: tasks.length,
    itemBuilder: (context, index) {
      final task = tasks[index];
      final isEven = index % 2 == 0;

      return Padding(
        padding: const EdgeInsets.all(1.0),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          tileColor: isEven ? Colors.blue : Colors.green, // Alternating colors
          leading: Icon(
            task.completed ? Icons.check_circle : Icons.circle_outlined,
          ),
          title: Text(
            task.name,
            style: TextStyle(
              decoration: task.completed ? TextDecoration.lineThrough : null,
              fontSize: 22,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Checkbox task completion
              Checkbox(
                value: task.completed,
                onChanged: (value) {
                  updateTask(index, value!); // Updates completion status
                },
              ),
              // Delete button
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => removeTasks(index), // Removes task
              ),
            ],
          ),
        ),
      );
    },
  );
}
