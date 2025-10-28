import 'package:flutter/material.dart';

class DemoScreen extends StatelessWidget {
  const DemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookSwap Demo'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BookSwap App Features:',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildFeatureCard(
              'Authentication',
              'Email/password signup with email verification',
              Icons.security,
            ),
            _buildFeatureCard(
              'Book Listings',
              'CRUD operations for textbook listings',
              Icons.book,
            ),
            _buildFeatureCard(
              'Real-time Swap System',
              'Initiate and manage book swap requests',
              Icons.swap_horiz,
            ),
            _buildFeatureCard(
              'State Management',
              'Provider pattern for reactive UI updates',
              Icons.refresh,
            ),
            _buildFeatureCard(
              'Image Upload',
              'Firebase Storage integration for book covers',
              Icons.image,
            ),
            const SizedBox(height: 20),
            const Text(
              'To use the full app, configure Firebase:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              '1. Create Firebase project\n'
              '2. Enable Auth, Firestore, Storage\n'
              '3. Update firebase_options.dart\n'
              '4. Add google-services.json',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String description, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }
}