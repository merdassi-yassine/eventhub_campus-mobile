import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/utils/app_formatters.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/primary_button.dart';

class EventCreateScreen extends StatefulWidget {
  const EventCreateScreen({super.key});

  @override
  State<EventCreateScreen> createState() => _EventCreateScreenState();
}

class _EventCreateScreenState extends State<EventCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController(text: 'Amphi A');
  final _capacityController = TextEditingController(text: '100');
  final List<String> _categories = [
    'Conference',
    'Hackathon',
    'Workshop',
    'Forum',
    'Club'
  ];
  String _selectedCategory = 'Conference';
  DateTime _startDate = DateTime.now().add(const Duration(days: 1, hours: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 1, hours: 3));
  bool _submitting = false;

  Future<void> _pickDateTime({required bool isStart}) async {
    final current = isStart ? _startDate : _endDate;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) {
      return;
    }

    final next =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startDate = next;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(hours: 2));
        }
      } else {
        _endDate = next.isAfter(_startDate)
            ? next
            : _startDate.add(const Duration(hours: 2));
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = SessionManager.instance.currentUser.value!;
    setState(() => _submitting = true);

    try {
      await ApiService.instance.createEvent({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory,
        'location': _locationController.text.trim(),
        'start_date': _startDate.toUtc().toIso8601String(),
        'end_date': _endDate.toUtc().toIso8601String(),
        'capacity': int.tryParse(_capacityController.text) ?? 50,
        'organizer_id': user.id,
        'status': 'scheduled',
      });
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evenement cree avec succes.')),
      );
      _formKey.currentState?.reset();
      setState(() {
        _titleController.clear();
        _descriptionController.clear();
        _locationController.text = 'Amphi A';
        _capacityController.text = '100';
        _selectedCategory = _categories.first;
        _startDate = DateTime.now().add(const Duration(days: 1, hours: 1));
        _endDate = DateTime.now().add(const Duration(days: 1, hours: 3));
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        children: [
          const PageBanner(
            eyebrow: 'PUBLICATION OFFICIELLE',
            title: 'Creation d un evenement',
            subtitle:
                'Preparez une annonce institutionnelle avec un formulaire clair, une presentation sobre et des informations utiles a la communaute universitaire.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSurfaceCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Informations generales',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _titleController,
                    label: 'Titre de l evenement',
                    prefixIcon: const Icon(Icons.edit_calendar_rounded),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Titre requis'
                            : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Objectif, public vise, programme, intervenants...',
                    maxLines: 4,
                    prefixIcon: const Icon(Icons.notes_rounded),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Description requise'
                            : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categorie',
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    items: _categories
                        .map((category) => DropdownMenuItem(
                            value: category, child: Text(category)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Logistique',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked = constraints.maxWidth < 720;
                      final locationField = AppTextField(
                        controller: _locationController,
                        label: 'Lieu',
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                                ? 'Lieu requis'
                                : null,
                      );
                      final capacityField = AppTextField(
                        controller: _capacityController,
                        label: 'Capacite',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.groups_rounded),
                        validator: (value) {
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Capacite invalide';
                          }
                          return null;
                        },
                      );

                      if (stacked) {
                        return Column(
                          children: [
                            locationField,
                            const SizedBox(height: AppSpacing.md),
                            capacityField,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: locationField),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: capacityField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked = constraints.maxWidth < 720;
                      final startField = _DateField(
                        label: 'Debut',
                        value: AppFormatters.dateTime(_startDate),
                        onTap: () => _pickDateTime(isStart: true),
                      );
                      final endField = _DateField(
                        label: 'Fin',
                        value: AppFormatters.dateTime(_endDate),
                        onTap: () => _pickDateTime(isStart: false),
                      );

                      if (stacked) {
                        return Column(
                          children: [
                            startField,
                            const SizedBox(height: AppSpacing.md),
                            endField,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: startField),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: endField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: _submitting
                        ? 'Publication en cours...'
                        : 'Publier l evenement',
                    icon: Icons.publish_rounded,
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(value, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
