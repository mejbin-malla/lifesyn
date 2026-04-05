import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.list),
                title: Text("My Tasks"),
              ),
            ),

            SizedBox(height: 10),

            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.add),
                title: Text("Add New Task"),
              ),
            ),

            SizedBox(height: 10),

            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.settings),
                title: Text("Settings"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
