import 'package:equatable/equatable.dart';

import '../models/reminder.dart';

/// Status umum yang digunakan untuk menggambarkan kondisi data reminder
/// di UI (awal, sedang memuat, sukses, atau gagal).
enum ReminderStatus { initial, loading, success, failure }

/// State utama untuk fitur reminder.
/// Menyimpan status proses, daftar reminder terkini, dan pesan error jika ada.
class ReminderState extends Equatable {
  final ReminderStatus status;
  final List<Reminder> reminders;
  final String? errorMessage;

  /// Constructor state dengan nilai default agar UI tetap stabil
  /// sebelum data dari Firestore masuk.
  const ReminderState({
    this.status = ReminderStatus.initial,
    this.reminders = const [],
    this.errorMessage,
  });

  /// Membuat salinan state dengan perubahan tertentu tanpa memodifikasi
  /// state lama (immutable state pattern).
  ReminderState copyWith({
    ReminderStatus? status,
    List<Reminder>? reminders,
    String? errorMessage,
  }) {
    return ReminderState(
      status: status ?? this.status,
      reminders: reminders ?? this.reminders,
      errorMessage: errorMessage,
    );
  }

  /// Properti yang dipakai Equatable untuk membandingkan state.
  /// Jika nilainya sama, UI tidak akan rebuild.
  @override
  List<Object?> get props => [status, reminders, errorMessage];
}
