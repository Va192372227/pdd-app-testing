import 'package:flutter/material.dart';
import 'package:secure_voting_system/routes/app_routes.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          ListTile(
            leading: Icon(Icons.question_answer),
            title: Text('How to vote?'),
            subtitle: Text('Navigate to the Voting screen, select a candidate, and confirm your vote.'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.security),
            title: Text('Is my vote private?'),
            subtitle: Text('Yes. Votes are encrypted and stored with a hashed voter ID.'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.contact_mail),
            title: Text('Contact Support'),
            subtitle: Text('Email support@securevote.example.com for assistance.'),
          ),
        ],
      ),
    );
  }
}
