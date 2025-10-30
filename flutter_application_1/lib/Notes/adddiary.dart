import 'package:flutter/material.dart';

class AddDiary extends StatefulWidget {
  final Function(String title, String text) onSave;
  final String? initialText;
  final String? initialTitle;
  final String? docID;

  const AddDiary({
    super.key,
    required this.onSave,
    this.initialText,
    this.initialTitle,
    this.docID,
  });

  @override
  State<AddDiary> createState() => _AddDiaryState();
}

class _AddDiaryState extends State<AddDiary> {
  late TextEditingController titleController;
  late TextEditingController noteController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.initialTitle ?? "",
    );
    noteController = TextEditingController(
      text: widget.initialText ?? "",
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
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
                      if (noteController.text.trim().isNotEmpty) {
                        widget.onSave(
                          titleController.text.trim(),
                          noteController.text.trim(),
                        );
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),

            // Title field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Title (optional)',
                  hintStyle: TextStyle(
                    fontSize: 22,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Divider(color: Colors.white24, thickness: 1),

            // Writing area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: noteController,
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