import 'package:flutter/material.dart';

class ActionChoiceModal extends StatelessWidget {
  final Function(String) onChoose;

  const ActionChoiceModal({super.key, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'What would you like to report?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => onChoose('alert'),
            icon: const Icon(Icons.add_alert),
            label: const Text('Incident / Alert'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50), // Make button full width
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => onChoose('food'),
            icon: const Icon(Icons.fastfood),
            label: const Text('Food Request'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50), // Make button full width
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
