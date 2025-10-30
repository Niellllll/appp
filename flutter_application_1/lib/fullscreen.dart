import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FullScreenNotePage extends StatelessWidget {
  final String noteText;
  final DateTime savedDate;
  final VoidCallback onEdit;

  const FullScreenNotePage({
    super.key,
    required this.noteText,
    required this.savedDate,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    String formattedDate = DateFormat(
      'MMMM d, yyyy – h:mm a',
    ).format(savedDate);

    return Scaffold(
      backgroundColor: const Color(0xFF2C2C2C),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar with edit + close
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Edit icon
                IconButton(
                  icon: const Icon(Icons.edit, size: 28, color: Colors.white),
                  onPressed: onEdit,
                ),
                // Close button
                IconButton(
                  icon: const Icon(Icons.close, size: 30, color: Colors.white),
                  onPressed: () {
                    SystemChrome.setEnabledSystemUIMode(
                      SystemUiMode.edgeToEdge,
                    );
                    Navigator.pop(context);
                  },
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Date
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                formattedDate,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 8),

            // Note content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  noteText,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
