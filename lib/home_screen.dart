import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'screens/api_demo_screen.dart';
import 'navigation/app_routes.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("LifeSync Dashboard"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginScreen(),
                ),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: Icon(Icons.wb_sunny, color: Colors.orange),
                title: Text("Weather: Sunny 28°C"),
                subtitle: Text("Perfect day for productivity!"),
              ),
            ),
            SizedBox(height: 12),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: Icon(Icons.mood, color: Colors.blue),
                title: Text("Mood: Happy"),
                subtitle: Text("AI suggests light tasks today"),
              ),
            ),
            SizedBox(height: 12),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: Icon(Icons.task_alt, color: Colors.green),
                title: Text("Today's Tasks"),
                subtitle: Text("• Study Flutter\n• Complete Lab 5"),
              ),
            ),
            SizedBox(height: 12),
            // new card for demonstrating API integration
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: Icon(Icons.cloud_download, color: Colors.blueAccent),
                title: Text("Fetch Posts (API)"),
                subtitle: Text("Tap to load data from a remote server"),
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.apiDemo);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
