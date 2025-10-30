import 'package:flutter/material.dart';

class AddDiary extends StatefulWidget {
  final Function(String) onSave;
  final String? initialText; // 👈 allow passing old note

  const AddDiary({super.key, required this.onSave, this.initialText});

  @override
  State<AddDiary> createState() => _AddDiaryState();
}

class _AddDiaryState extends State<AddDiary> {
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.initialText ?? "", // 👈 prefill if editing
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 28,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.save, size: 28, color: Colors.white),
                    onPressed: () {
                      if (controller.text.trim().isNotEmpty) {
                        widget.onSave(controller.text.trim());
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),

            // Writing area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: controller,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Write something...',
                    hintStyle: TextStyle(
                      fontSize: 18,
                      color: Colors.white54,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
