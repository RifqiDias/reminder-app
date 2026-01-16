# Reminder App (Flutter + Firestore + Local Notifications)

Aplikasi reminder dengan fitur:
- CRUD reminder (tambah, edit, hapus, selesai).
- Penyimpanan berbasis akun di Firestore.
- Local notification terjadwal sesuai waktu reminder.
- UI modern + alur autentikasi email/password.

## Fitur Utama
- Multi-reminder dalam satu hari.
- Penyimpanan per user (path Firestore: `users/{uid}/reminders`).
- Notifikasi lokal sesuai tanggal dan waktu yang dipilih.
- Quick create waktu 1/3/5/10 menit dari sekarang.
- Validasi waktu minimal 30 detik dari waktu saat ini.

## Struktur Singkat
- `lib/bloc/` : state management berbasis Cubit.
- `lib/models/` : model data reminder.
- `lib/repositories/` : akses data Firestore.
- `lib/services/` : local notifications + timezone.
- `lib/screens/` : UI login, home, create/edit.

## Setup Firebase
1) Buat project di Firebase Console.
2) Tambahkan Android app:
   - Package name: `com.example.reminderapp` (atau sesuaikan `applicationId`)
   - Download `google-services.json` ke `android/app/`.
3) Aktifkan Email/Password di Authentication.
4) Atur Firestore Rules:
```rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/reminders/{reminderId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Setup Notifikasi (Android)
Pastikan izin berikut sudah aktif:
- Notifications: **Allow**
- Alarms & reminders: **Allow**

Jika notifikasi tidak muncul:
1) Uninstall app untuk reset permission & channel.
2) Jalankan ulang `flutter run`.
3) Buat reminder 1-2 menit dari sekarang.

## Menjalankan Aplikasi
```bash
flutter pub get
flutter run
```

## Build Icons
Ikon aplikasi dibuat dari `assets/app_icon.png` dengan `flutter_launcher_icons`.
```bash
flutter pub run flutter_launcher_icons
```

## Screenshots
Preview:

![App preview](assets/screenshots/preview.gif)

Screens:

![Screenshot 1](assets/screenshots/screenshot_01.jpeg)
![Screenshot 2](assets/screenshots/screenshot_02.jpeg)
![Screenshot 3](assets/screenshots/screenshot_03.jpeg)
![Screenshot 4](assets/screenshots/screenshot_04.jpeg)
![Screenshot 5](assets/screenshots/screenshot_05.jpeg)
![Screenshot 6](assets/screenshots/screenshot_06.jpeg)
![Screenshot 7](assets/screenshots/screenshot_07.jpeg)
![Screenshot 8](assets/screenshots/screenshot_08.jpeg)

## Catatan
- Waktu reminder disimpan sebagai Firestore `Timestamp`.
- Notifikasi menggunakan channel `reminders_channel_v2`.

## Copyright
Copyright (c) 2026 Rifqi (rifqidias6@gmail.com)
