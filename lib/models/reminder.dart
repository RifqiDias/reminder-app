import 'package:cloud_firestore/cloud_firestore.dart';

class Reminder {
  /// ID dokumen Firestore.
  String id;
  /// Judul utama reminder.
  String title;
  /// Catatan tambahan (opsional).
  String description;
  /// Waktu reminder yang dipilih user.
  DateTime dateTime;
  /// Status selesai/belum.
  bool isCompleted;
  /// ID notifikasi lokal yang dipakai untuk schedule/cancel.
  int notificationId;

  /// Constructor model Reminder.
  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isCompleted = false,
    required this.notificationId,
  });

  /// Konversi model ke Map agar bisa disimpan ke Firestore.
  /// dateTime disimpan sebagai Timestamp agar akurat di server.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'isCompleted': isCompleted,
      'notificationId': notificationId,
    };
  }

  /// Membuat instance Reminder dari Map Firestore.
  /// Menangani format tanggal lama (String) maupun Timestamp.
  factory Reminder.fromMap(String id, Map<String, dynamic> map) {
    final dynamic dateValue = map['dateTime'];
    DateTime parsedDate;
    if (dateValue is Timestamp) {
      parsedDate = dateValue.toDate();
    } else if (dateValue is String) {
      parsedDate = DateTime.parse(dateValue);
    } else {
      parsedDate = DateTime.now();
    }

    final dynamic notificationValue = map['notificationId'];
    final int parsedNotificationId = notificationValue is int
        ? notificationValue
        : int.tryParse(notificationValue?.toString() ?? '') ?? 0;

    return Reminder(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: parsedDate,
      isCompleted: map['isCompleted'] ?? false,
      notificationId: parsedNotificationId,
    );
  }

  /// Membuat salinan Reminder dengan perubahan tertentu.
  /// Berguna untuk update tanpa mengubah object lama.
  Reminder copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    bool? isCompleted,
    int? notificationId,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      notificationId: notificationId ?? this.notificationId,
    );
  }
}
