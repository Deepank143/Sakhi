import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/appointment.dart';
import '../../data/pregnancy_repository.dart';

/// Appointments screen for logging pregnancy appointments
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(upcomingAppointmentsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/pregnancy'),
        ),
        title: const Text('Appointments'),
      ),
      body: appointments.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                return _AppointmentCard(appointment: appointments[index]);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAppointment(context, ref),
        backgroundColor: AppColors.fertility,
        icon: const Icon(Icons.add),
        label: const Text('Add Appointment'),
      ),
    );
  }

  void _showAddAppointment(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _AddAppointmentSheet(
        onSave: (appointment) async {
          await ref
              .read(pregnancyRepositoryProvider)
              .saveAppointment(appointment);
          if (context.mounted) {
            Navigator.pop(sheetContext);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Appointment added!'),
                backgroundColor: AppColors.success,
              ),
            );
            // Force refresh
            ref.invalidate(appointmentsProvider);
          }
        },
      ),
    );
  }
}

class _AddAppointmentSheet extends StatefulWidget {
  final Future<void> Function(Appointment appointment) onSave;

  const _AddAppointmentSheet({required this.onSave});

  @override
  State<_AddAppointmentSheet> createState() => _AddAppointmentSheetState();
}

class _AddAppointmentSheetState extends State<_AddAppointmentSheet> {
  final _titleController = TextEditingController();
  final _doctorController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDateTime;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );

      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _saveAppointment() async {
    if (_titleController.text.isEmpty || _selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in title and date/time'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final appointment = Appointment(
      id: const Uuid().v4(),
      title: _titleController.text,
      dateTime: _selectedDateTime!,
      doctor: _doctorController.text.isNotEmpty ? _doctorController.text : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      type: _titleController.text.toLowerCase().contains('scan')
          ? AppointmentType.scan
          : AppointmentType.checkup,
    );

    await widget.onSave(appointment);
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add Appointment',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title *',
              hintText: 'e.g., Ultrasound, Checkup',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _doctorController,
            decoration: const InputDecoration(
              labelText: 'Doctor Name',
              hintText: 'e.g., Dr. Sharma',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: 'Date & Time *',
              hintText: _selectedDateTime != null
                  ? _formatDateTime(_selectedDateTime!)
                  : 'Tap to select',
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            readOnly: true,
            onTap: _pickDateTime,
            controller: TextEditingController(
              text: _selectedDateTime != null
                  ? _formatDateTime(_selectedDateTime!)
                  : '',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'e.g., Fasting required',
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : _saveAppointment,
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save Appointment'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_note,
              size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            'No appointments yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first appointment',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;

  const _AppointmentCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final color = appointment.type == AppointmentType.scan
        ? AppColors.fertility
        : AppColors.pregnancy;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              appointment.type == AppointmentType.scan
                  ? Icons.medical_services
                  : Icons.event,
              color: color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (appointment.doctor != null &&
                    appointment.doctor!.isNotEmpty)
                  Text(
                    appointment.doctor!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
              ],
            ),
          ),
          _getDaysAwayChip(context),
        ],
      ),
    );
  }

  Widget _getDaysAwayChip(BuildContext context) {
    final daysAway = appointment.dateTime.difference(DateTime.now()).inDays;
    final color = daysAway <= 3 ? AppColors.warning : AppColors.fertility;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        daysAway == 0
            ? 'Today'
            : daysAway == 1
                ? 'Tomorrow'
                : 'in $daysAway days',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }
}
