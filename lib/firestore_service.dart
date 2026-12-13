import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // Reference to the 'notes' collection
  final CollectionReference notes = FirebaseFirestore.instance.collection(
    'notes',
  );

  // CREATE: Add a new note
  Future<void> addNote(String noteText) {
    return notes.add({'note': noteText, 'timestamp': Timestamp.now()});
  }

  // READ: Get real-time stream of notes ordered by newest first
  Stream<QuerySnapshot> getNotesStream() {
    return notes.orderBy('timestamp', descending: true).snapshots();
  }

  // UPDATE: Update an existing note by document ID
  Future<void> updateNote(String docID, String newNoteText) {
    return notes.doc(docID).update({
      'note': newNoteText,
      'timestamp': Timestamp.now(),
    });
  }

  // DELETE: Delete a note by document ID
  Future<void> deleteNote(String docID) {
    return notes.doc(docID).delete();
  }
}
