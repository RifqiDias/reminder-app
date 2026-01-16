import '../models/reminder.dart';

/// Kontrak dasar untuk sumber data reminder.
/// Bisa diimplementasi oleh Firestore, SQLite, atau storage lainnya.
abstract class ReminderRepository {
  /// Stream realtime daftar reminder.
  Stream<List<Reminder>> watchReminders();
  /// Menambah reminder baru.
  Future<void> addReminder(Reminder reminder);
  /// Memperbarui reminder.
  Future<void> updateReminder(Reminder reminder);
  /// Menghapus reminder berdasarkan ID.
  Future<void> deleteReminder(String id);
}
