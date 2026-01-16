import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/reminder.dart';
import 'reminder_repository.dart';

/// Implementasi repository yang menyimpan reminder ke Firestore
/// berdasarkan user yang sedang login.
class FirestoreReminderRepository implements ReminderRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Mengizinkan injection Firestore/Auth untuk testing.
  FirestoreReminderRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  /// Mengembalikan koleksi reminder milik user saat ini.
  /// Melempar error jika user belum login.
  CollectionReference<Map<String, dynamic>> _userCollection() {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('User must be authenticated before accessing Firestore.');
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('reminders');
  }

  @override
  /// Stream realtime reminder user, diurutkan berdasarkan dateTime.
  Stream<List<Reminder>> watchReminders() {
    return _userCollection()
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reminder.fromMap(doc.id, doc.data()))
            .toList());
  }

  @override
  /// Menambahkan reminder baru ke koleksi user.
  Future<void> addReminder(Reminder reminder) async {
    await _userCollection().add(reminder.toMap());
  }

  @override
  /// Memperbarui reminder tertentu.
  Future<void> updateReminder(Reminder reminder) async {
    await _userCollection().doc(reminder.id).update(reminder.toMap());
  }

  @override
  /// Menghapus reminder berdasarkan ID.
  Future<void> deleteReminder(String id) async {
    await _userCollection().doc(id).delete();
  }
}
