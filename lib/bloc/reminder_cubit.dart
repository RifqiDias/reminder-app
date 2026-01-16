import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';
import '../services/notification_service.dart';
import 'reminder_state.dart';

/// Cubit untuk mengelola state reminder secara sederhana (tanpa event).
/// Semua operasi CRUD dan penjadwalan notifikasi di-handle di sini.
class ReminderCubit extends Cubit<ReminderState> {
  final ReminderRepository _repository;
  final NotificationService _notificationService;
  StreamSubscription<List<Reminder>>? _subscription;

  /// Inisialisasi Cubit dengan repository (Firestore) dan service notifikasi.
  ReminderCubit({
    required ReminderRepository repository,
    required NotificationService notificationService,
  }) : _repository = repository,
       _notificationService = notificationService,
       super(const ReminderState());

  /// Mulai berlangganan perubahan data reminder dari Firestore.
  /// Setiap perubahan akan memperbarui state untuk UI.
  void subscribe() {
    emit(state.copyWith(status: ReminderStatus.loading));
    _subscription?.cancel();
    _subscription = _repository.watchReminders().listen(
      (reminders) async {
        await _scheduleReminders(reminders);
        emit(
          state.copyWith(status: ReminderStatus.success, reminders: reminders),
        );
      },
      onError: (error) {
        emit(
          state.copyWith(
            status: ReminderStatus.failure,
            errorMessage: error.toString(),
          ),
        );
      },
    );
  }

  /// Meminta izin notifikasi di OS, lalu jadwalkan ulang reminder yang ada.
  /// Berguna saat pertama kali masuk HomeScreen.
  Future<bool> ensurePermissions() async {
    final granted = await _notificationService.requestPermissions();
    await _scheduleReminders(state.reminders);
    return granted;
  }

  /// Membuat reminder baru di Firestore dan menjadwalkan notifikasinya.
  Future<void> createReminder({
    required String title,
    required String description,
    required DateTime dateTime,
  }) async {
    try {
      await _ensureNotificationsReady();
      final reminder = Reminder(
        id: '',
        title: title,
        description: description,
        dateTime: dateTime,
        notificationId: _generateNotificationId(),
      );
      await _repository.addReminder(reminder);
      await _notificationService.scheduleReminder(reminder);
    } catch (error) {
      emit(
        state.copyWith(
          status: ReminderStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Memperbarui reminder di Firestore dan menyesuaikan jadwal notifikasi.
  Future<void> updateReminder(Reminder reminder) async {
    try {
      await _ensureNotificationsReady();
      await _repository.updateReminder(reminder);
      await _notificationService.scheduleReminder(reminder);
    } catch (error) {
      emit(
        state.copyWith(
          status: ReminderStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Menghapus reminder dan membatalkan notifikasi yang terkait.
  Future<void> deleteReminder(Reminder reminder) async {
    try {
      await _repository.deleteReminder(reminder.id);
      await _notificationService.cancelReminder(reminder.notificationId);
    } catch (error) {
      emit(
        state.copyWith(
          status: ReminderStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Mengubah status selesai/tidak, simpan ke Firestore,
  /// dan update notifikasi sesuai statusnya.
  Future<void> toggleReminder({
    required Reminder reminder,
    required bool isCompleted,
  }) async {
    try {
      await _ensureNotificationsReady();
      final updated = reminder.copyWith(isCompleted: isCompleted);
      await _repository.updateReminder(updated);
      await _notificationService.scheduleReminder(updated);
    } catch (error) {
      emit(
        state.copyWith(
          status: ReminderStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Memastikan notifikasi diizinkan sebelum scheduling.
  /// Jika ditolak, lempar error agar UI bisa memberi tahu pengguna.
  Future<void> _ensureNotificationsReady() async {
    final enabled = await _notificationService.areNotificationsEnabled();
    if (!enabled) {
      final granted = await _notificationService.requestPermissions();
      if (!granted) {
        throw StateError(
          'Notifications are disabled. Enable them in Settings.',
        );
      }
    }
  }

  /// Menjadwalkan semua reminder yang sedang ada pada state.
  /// Jika notificationId kosong (0), dibuatkan ID baru.
  Future<void> _scheduleReminders(List<Reminder> reminders) async {
    try {
      await _ensureNotificationsReady();
    } catch (error) {
      emit(
        state.copyWith(
          status: ReminderStatus.failure,
          errorMessage: error.toString(),
        ),
      );
      return;
    }
    for (final reminder in reminders) {
      if (reminder.notificationId == 0) {
        final updated = reminder.copyWith(
          notificationId: _generateNotificationId(),
        );
        await _repository.updateReminder(updated);
        await _notificationService.scheduleReminder(updated);
      } else {
        await _notificationService.scheduleReminder(reminder);
      }
    }
  }

  /// Membuat ID notifikasi unik berbasis waktu mikrodetik.
  /// Dibatasi agar kompatibel dengan rentang integer di Android.
  int _generateNotificationId() {
    final raw = DateTime.now().microsecondsSinceEpoch % 2147483647;
    return raw == 0 ? 1 : raw;
  }

  /// Membersihkan subscription saat Cubit ditutup untuk mencegah memory leak.
  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
