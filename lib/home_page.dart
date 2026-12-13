import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'firestore_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService firestoreService = FirestoreService();
  final TextEditingController textController = TextEditingController();

  // Dialog box to add or edit a note
  void openNoteBox({String? docID, String? existingText}) {
    if (existingText != null) {
      textController.text = existingText;
    } else {
      textController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docID == null ? 'New Note' : 'Edit Note'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter your note...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              textController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isEmpty) return;

              if (docID == null) {
                firestoreService.addNote(textController.text.trim());
              } else {
                firestoreService.updateNote(docID, textController.text.trim());
              }

              textController.clear();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rachel Notes', style: TextStyle(fontWeight: .bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ElevatedButton(
              onPressed: () => openNoteBox(),
              child: const Text('Add Notes'),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getNotesStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notesList = snapshot.data!.docs;

          if (notesList.isEmpty) {
            return const Center(
              child: Text('No notes yet. Click "Add Notes" above!'),
            );
          }

          return ListView.builder(
            itemCount: notesList.length,
            itemBuilder: (context, index) {
              DocumentSnapshot document = notesList[index];
              String docID = document.id;
              Map<String, dynamic> data =
                  document.data() as Map<String, dynamic>;
              String noteText = data['note'] ?? '';

              return ListTile(
                title: Text(
                  noteText,
                  style: const TextStyle(fontWeight: .w600),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () =>
                          openNoteBox(docID: docID, existingText: noteText),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => firestoreService.deleteNote(docID),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
