import 'package:flutter/material.dart';

class ElectionListScreen extends StatelessWidget {
  const ElectionListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Elections')),
      body: const Center(child: Text('Election List Placeholder')),
    );
  }
}
