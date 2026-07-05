import 'package:flutter/material.dart';

// This is the new main page for a logged-in user.
class HomePage extends StatelessWidget {
  // A constructor is required for the widget test to find it.
  const HomePage({super.key});

  // You would typically include logic here to:
  // 1. Fetch user data (e.g., name, profile picture).
  // 2. Display the main application content (e.g., a list of items, a map, etc.).

  @override
  Widget build(BuildContext context) {
    // Scaffold provides the basic visual structure for the app.
    return Scaffold(
      appBar: AppBar(
        // The title helps confirm in the test that this page is visible.
        title: const Text('Airloo Dashboard'),
        automaticallyImplyLeading:
            false, // Prevents a back button on the main screen
        actions: [
          // Placeholder for a logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // TODO: Implement logout logic (clear shared preferences, navigate to SignUpPage)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logout functionality goes here')),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.home_filled, size: 80, color: Colors.blueGrey),
            SizedBox(height: 20),
            Text(
              'Welcome Back to Airloo!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Your main content goes here.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
