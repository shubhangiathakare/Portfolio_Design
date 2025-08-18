import 'package:flutter/material.dart';

class ContactsScreen extends StatelessWidget {
  static const String routeName = '/contacts';
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trusted Contacts')),
      body: const Center(
        child: Text('Contacts management coming soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}