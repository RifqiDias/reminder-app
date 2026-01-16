import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

import '../bloc/reminder_cubit.dart';
import '../models/reminder.dart';

/// Layar untuk membuat atau mengedit reminder.
class AddReminderScreen extends StatefulWidget {
  final Reminder? reminder;

  /// Jika reminder diisi, maka mode edit; jika null, mode create.
  const AddReminderScreen({super.key, this.reminder});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

/// State form create/edit reminder.
class _AddReminderScreenState extends State<AddReminderScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late DateTime _selectedDateTime;

  /// Menampilkan Cupertino date-time picker dalam modal bottom sheet.
  Future<void> _selectDateTime(BuildContext context) async {
    DateTime tempDateTime = _selectedDateTime;
    final minimumDate = DateTime.now().add(const Duration(seconds: 30));

    await showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 320,
        padding: const EdgeInsets.only(top: 12),
        color: const Color(0xFFFFFEFA),
        child: Column(
          children: [
            SizedBox(
              height: 220,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.dateAndTime,
                initialDateTime: _selectedDateTime.isBefore(minimumDate)
                    ? minimumDate
                    : _selectedDateTime,
                minimumDate: minimumDate,
                maximumDate: DateTime(2101),
                onDateTimeChanged: (value) {
                  tempDateTime = value;
                },
              ),
            ),
            const SizedBox(height: 8),
            CupertinoButton(
              child: const Text('Done'),
              onPressed: () {
                setState(() {
                  _selectedDateTime = tempDateTime;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Mengatur waktu reminder secara cepat (1/3/5/10 menit dari sekarang).
  void _setQuickTime(Duration offset) {
    setState(() {
      _selectedDateTime = DateTime.now().add(offset);
    });
  }

  /// Inisialisasi form berdasarkan mode create/edit.
  @override
  void initState() {
    super.initState();
    final reminder = widget.reminder;
    if (reminder != null) {
      _titleController.text = reminder.title;
      _descriptionController.text = reminder.description;
      _selectedDateTime = reminder.dateTime;
    } else {
      _selectedDateTime = DateTime.now().add(const Duration(minutes: 5));
    }
  }

  /// Validasi input lalu simpan reminder melalui Cubit.
  void _saveReminder() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final now = DateTime.now();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title is required.')));
      return;
    }
    if (_selectedDateTime.isBefore(now.add(const Duration(seconds: 30)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose a time at least 30 seconds from now.'),
        ),
      );
      return;
    }

    if (widget.reminder == null) {
      context.read<ReminderCubit>().createReminder(
            title: title,
            description: description,
            dateTime: _selectedDateTime,
          );
    } else {
      final updated = widget.reminder!.copyWith(
        title: title,
        description: description,
        dateTime: _selectedDateTime,
      );
      context.read<ReminderCubit>().updateReminder(updated);
    }

    Navigator.pop(context);
  }

  /// Membangun UI form create/edit reminder.
  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('EEE, dd MMM yyyy • HH:mm');
    final isEditing = widget.reminder != null;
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

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF6F2E8),
              Color(0xFFF0F6FF),
              Color(0xFFFFF1F5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: -60,
                right: -30,
                child: _GlowBlob(size: 160, color: Color(0xFFA0E9FF)),
              ),
              const Positioned(
                bottom: -80,
                left: -20,
                child: _GlowBlob(size: 200, color: Color(0xFFFFC4A3)),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isEditing ? 'Edit Reminder' : 'Create Reminder',
                          style: headlineStyle,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isEditing
                          ? 'Update the details and time for this reminder.'
                          : 'Set a title, optional note, and time you want.',
                      style: subtitleStyle,
                    ),
                    const SizedBox(height: 24),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reminder details',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Note (optional)',
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Schedule',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _QuickTimeChip(
                                label: '1 min',
                                onTap: () => _setQuickTime(const Duration(minutes: 1)),
                              ),
                              _QuickTimeChip(
                                label: '3 min',
                                onTap: () => _setQuickTime(const Duration(minutes: 3)),
                              ),
                              _QuickTimeChip(
                                label: '5 min',
                                onTap: () => _setQuickTime(const Duration(minutes: 5)),
                              ),
                              _QuickTimeChip(
                                label: '10 min',
                                onTap: () => _setQuickTime(const Duration(minutes: 10)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  formatter.format(_selectedDateTime),
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => _selectDateTime(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF101828),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Pick time'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveReminder,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: const Color(0xFF101828),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          isEditing ? 'Update Reminder' : 'Save Reminder',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu dengan efek ringan untuk menampung input form.
class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  /// Membangun container dengan border dan shadow halus.
  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: child,
    );
  }
}

/// Chip cepat untuk memilih waktu reminder dengan sekali tap.
class _QuickTimeChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickTimeChip({required this.label, required this.onTap});

  /// Membangun UI chip yang bisa ditekan.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE1E1E1)),
        ),
        child: Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Ornamen dekoratif untuk background create/edit.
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
