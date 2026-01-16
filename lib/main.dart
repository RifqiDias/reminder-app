import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';
import 'bloc/reminder_cubit.dart';
import 'repositories/firestore_reminder_repository.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

/// Entry point aplikasi.
/// Inisialisasi Firebase dan service notifikasi sebelum menjalankan UI.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(MyApp(notificationService: notificationService));
}

/// Root widget aplikasi yang menentukan tema dan routing awal.
class MyApp extends StatelessWidget {
  final NotificationService notificationService;

  /// Menerima NotificationService agar dapat dipakai di seluruh aplikasi.
  const MyApp({super.key, required this.notificationService});

  @override
  /// Membangun MaterialApp dan menentukan layar berdasarkan status login.
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reminder App',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      // Dengarkan perubahan status autentikasi untuk menentukan layar.
      home: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData) {
            return const LoginScreen();
          }

          // Jika sudah login, pasang Cubit dan tampilkan HomeScreen.
          return BlocProvider(
            create: (_) => ReminderCubit(
              repository: FirestoreReminderRepository(),
              notificationService: notificationService,
            )..subscribe(),
            child: const HomeScreen(),
          );
        },
      ),
    );
  }
}
