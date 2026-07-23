import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/infrastructure/plants/plant_photo_storage.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/watering_frequency.dart';
import 'package:bloom/presentation/plants/widgets/bloom_button.dart';
import 'package:bloom/presentation/plants/widgets/bloom_choice_chip.dart';
import 'package:bloom/presentation/plants/widgets/field_label.dart';
import 'package:bloom/presentation/plants/widgets/plant_image_picker.dart';

/// "Add a New Buddy" — the plant creation form. Also reachable from the empty
/// states and the dashed garden card. On save it hands control back to the
/// caller (which returns to My Garden) via [onSaved].
class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

enum _LastWatered { today, yesterday, custom }

class _AddPlantPageState extends State<AddPlantPage> {
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _notesController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _photoStorage = PlantPhotoStorage();

  int _avatarIndex = 0;
  String? _photoPath;
  WateringFrequency _frequency = WateringFrequency.daily;
  _LastWatered _lastWatered = _LastWatered.today;
  DateTime _customDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _lastWateredDate {
    final now = DateTime.now();
    switch (_lastWatered) {
      case _LastWatered.today:
        return now;
      case _LastWatered.yesterday:
        return now.subtract(const Duration(days: 1));
      case _LastWatered.custom:
        return _customDate;
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      final previous = _photoPath;
      final saved = await _photoStorage.save(picked.path);
      if (!mounted) return;
      setState(() => _photoPath = saved);
      // Discard the previous unsaved selection so it doesn't linger on disk.
      await _photoStorage.delete(previous);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Couldn't load that image. Please try again."),
          ),
        );
    }
  }

  Future<void> _removePhoto() async {
    final previous = _photoPath;
    setState(() => _photoPath = null);
    await _photoStorage.delete(previous);
  }

  void _selectAvatar(int index) {
    // Choosing an avatar means the plant no longer uses a photo.
    final previous = _photoPath;
    setState(() {
      _avatarIndex = index;
      _photoPath = null;
    });
    _photoStorage.delete(previous);
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _customDate = picked;
        _lastWatered = _LastWatered.custom;
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please give your buddy a name.')),
        );
      return;
    }

    context.read<PlantBloc>().add(
      PlantAdded(
        name: name,
        species: _typeController.text.trim().isEmpty
            ? null
            : _typeController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        wateringIntervalDays: _frequency.days,
        avatarIndex: _avatarIndex,
        photoPath: _photoPath,
        lastWateredAt: _lastWateredDate,
      ),
    );

    _resetForm();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$name has joined your garden!')));
    widget.onSaved();
  }

  void _resetForm() {
    _nameController.clear();
    _typeController.clear();
    _notesController.clear();
    setState(() {
      _avatarIndex = 0;
      // Clear the reference only — the file now belongs to the saved plant, so
      // it must not be deleted here.
      _photoPath = null;
      _frequency = WateringFrequency.daily;
      _lastWatered = _LastWatered.today;
      _customDate = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.safeMargin,
        BloomSpacing.base,
        BloomSpacing.safeMargin,
        BloomSpacing.sectionGap,
      ),
      children: [
        Text('Add a New Buddy', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          "Let's grow your botanical family together!",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: BloomPalette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: BloomSpacing.sectionGap),

        const FieldLabel('Plant Photo'),
        const SizedBox(height: 8),
        PlantImagePicker(
          avatarIndex: _avatarIndex,
          photoPath: _photoPath,
          onAvatarSelected: _selectAvatar,
          onUploadPhoto: _pickPhoto,
          onRemovePhoto: _removePhoto,
        ),
        const SizedBox(height: BloomSpacing.sectionGap),

        const FieldLabel('Plant Name'),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          maxLength: 30,
          decoration: const InputDecoration(hintText: 'e.g. Sir Fern-a-lot'),
        ),
        const SizedBox(height: BloomSpacing.base),

        const FieldLabel('Plant Type'),
        const SizedBox(height: 8),
        TextField(
          controller: _typeController,
          textCapitalization: TextCapitalization.words,
          maxLength: 30,
          decoration: const InputDecoration(hintText: 'e.g. Red Rose'),
        ),
        const SizedBox(height: BloomSpacing.base),

        const FieldLabel('Notes'),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 4,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: 'Add extra care details here...',
          ),
        ),
        const SizedBox(height: BloomSpacing.sectionGap),

        const FieldLabel('Watering Frequency'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final f in WateringFrequency.values)
              BloomChoiceChip(
                label: f.label,
                selected: _frequency == f,
                onTap: () => setState(() => _frequency = f),
              ),
          ],
        ),
        const SizedBox(height: BloomSpacing.sectionGap),

        const FieldLabel('When did you last water it?'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            BloomChoiceChip(
              label: 'Today',
              selected: _lastWatered == _LastWatered.today,
              onTap: () => setState(() => _lastWatered = _LastWatered.today),
            ),
            BloomChoiceChip(
              label: 'Yesterday',
              selected: _lastWatered == _LastWatered.yesterday,
              onTap: () =>
                  setState(() => _lastWatered = _LastWatered.yesterday),
            ),
            BloomChoiceChip(
              label: _lastWatered == _LastWatered.custom
                  ? _formatCustom()
                  : 'Custom Date',
              icon: Icons.calendar_today_rounded,
              selected: _lastWatered == _LastWatered.custom,
              onTap: _pickCustomDate,
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.sectionGap),

        BloomButton(
          label: 'Save Plant',
          icon: Icons.add_circle_outline_rounded,
          onPressed: _save,
        ),
      ],
    );
  }

  String _formatCustom() {
    final d = _customDate;
    return '${d.day}/${d.month}/${d.year}';
  }
}
