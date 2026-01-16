import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../bloc/reminder_cubit.dart';
import '../bloc/reminder_state.dart';
import '../models/reminder.dart';
import 'add_reminder_screen.dart';

/// Layar utama untuk menampilkan daftar reminder.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// State HomeScreen, menangani izin notifikasi dan back-press.
class _HomeScreenState extends State<HomeScreen> {
  DateTime? _lastBackPressedAt;

  @override
  /// Meminta izin notifikasi setelah frame pertama tampil.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final granted = await context.read<ReminderCubit>().ensurePermissions();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enable notifications to receive reminders.'),
          ),
        );
      }
    });
  }

  @override
  /// Membangun UI home: header, daftar reminder, dan tombol tambah.
  Widget build(BuildContext context) {
    final formatter = DateFormat('EEE, dd MMM yyyy • HH:mm');
    final headlineStyle = GoogleFonts.spaceGrotesk(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF0A0A0A),
    );
    final subtitleStyle = GoogleFonts.spaceGrotesk(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF505050),
    );

    // Menangani back button agar harus ditekan 2x untuk keluar.
    return WillPopScope(
      onWillPop: () async {
        final now = DateTime.now();
        final lastPressed = _lastBackPressedAt;
        if (lastPressed == null ||
            now.difference(lastPressed) > const Duration(seconds: 2)) {
          _lastBackPressedAt = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Press back again to exit.')),
          );
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFF2F6FF),
                Color(0xFFFFF5EE),
                Color(0xFFF5F0FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                const Positioned(
                  top: -80,
                  right: -40,
                  child: _GlowBlob(size: 200, color: Color(0xFFA0E9FF)),
                ),
                const Positioned(
                  bottom: -100,
                  left: -30,
                  child: _GlowBlob(size: 220, color: Color(0xFFFFC4A3)),
                ),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Your Day', style: headlineStyle),
                                const SizedBox(height: 6),
                                Text(
                                  'Plan, focus, and finish on time.',
                                  style: subtitleStyle,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout),
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                    child: BlocConsumer<ReminderCubit, ReminderState>(
                        listener: (context, state) {
                          if (state.status == ReminderStatus.failure &&
                              state.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(state.errorMessage!)),
                            );
                          }
                        },
                        builder: (context, state) {
                          if (state.status == ReminderStatus.loading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                        if (state.reminders.isEmpty) {
                            return Center(
                              child: _EmptyState(
                                onAdd: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: context.read<ReminderCubit>(),
                                        child: const AddReminderScreen(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                            itemCount: state.reminders.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final reminder = state.reminders[index];
                              return Dismissible(
                                key: ValueKey(reminder.id),
                                background: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                direction: DismissDirection.startToEnd,
                                onDismissed: (_) {
                                  context
                                      .read<ReminderCubit>()
                                      .deleteReminder(reminder);
                                },
                                child: _ReminderCard(
                                  reminder: reminder,
                                  formatter: formatter,
                                  onToggle: (value) {
                                    context.read<ReminderCubit>().toggleReminder(
                                          reminder: reminder,
                                          isCompleted: value,
                                        );
                                  },
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BlocProvider.value(
                                          value: context.read<ReminderCubit>(),
                                          child: AddReminderScreen(
                                            reminder: reminder,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF101828),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<ReminderCubit>(),
                  child: const AddReminderScreen(),
                ),
              ),
            );
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

/// Kartu tampilan reminder per item pada list.
class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final DateFormat formatter;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  const _ReminderCard({
    required this.reminder,
    required this.formatter,
    required this.onToggle,
    required this.onTap,
  });

  /// Membangun tampilan kartu reminder beserta status checkbox.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8E2D8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: reminder.isCompleted
                    ? const Color(0xFFE0F2E9)
                    : const Color(0xFFFFF2D6),
              ),
              child: Icon(
                reminder.isCompleted ? Icons.check : Icons.notifications,
                color: reminder.isCompleted
                    ? const Color(0xFF1B7F5B)
                    : const Color(0xFFC47A00),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF141414),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reminder.description.isEmpty
                        ? formatter.format(reminder.dateTime)
                        : reminder.description,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 13,
                      color: const Color(0xFF5F5F5F),
                    ),
                  ),
                  if (reminder.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      formatter.format(reminder.dateTime),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        color: const Color(0xFF7A7A7A),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Checkbox(
              value: reminder.isCompleted,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                onToggle(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan kosong ketika belum ada reminder.
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  /// Membangun UI empty state dengan CTA tambah reminder.
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE6F3FF),
            ),
            child: const Icon(
              Icons.alarm_add,
              size: 42,
              color: Color(0xFF2369B1),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No reminders yet',
            textAlign: TextAlign.center,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first reminder and stay on schedule.',
            textAlign: TextAlign.center,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              color: const Color(0xFF5F5F5F),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              backgroundColor: const Color(0xFF101828),
              foregroundColor: Colors.white,
            ),
            child: const Text('Create reminder'),
          ),
        ],
      ),
    );
  }
}

/// Ornamen dekoratif untuk background home.
class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowBlob({required this.size, required this.color});

  /// Membangun lingkaran gradient transparan.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.55),
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }
}
