import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/infrastructure/plants/plant_photo_storage.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/watering_frequency.dart';
import 'package:bloom/presentation/plants/widgets/bloom_app_bar.dart';
import 'package:bloom/presentation/plants/widgets/bloom_button.dart';
import 'package:bloom/presentation/plants/widgets/bloom_choice_chip.dart';
import 'package:bloom/presentation/plants/widgets/field_label.dart';
import 'package:bloom/presentation/plants/widgets/plant_image_picker.dart';

/// "Edit Plant Buddy" — edits an existing plant. Reached from the edit action
/// on the profile screen. Saving updates the unified plant data everywhere;
/// removing deletes it and returns to the garden.
class EditPlantPage extends StatefulWidget {
  const EditPlantPage({super.key, required this.plant});

  final Plant plant;

  static Future<void> push(BuildContext context, Plant plant) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditPlantPage(plant: plant)),
    );
  }

  @override
  State<EditPlantPage> createState() => _EditPlantPageState();
}

class _EditPlantPageState extends State<EditPlantPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _notesController;
  final _imagePicker = ImagePicker();
  final _photoStorage = PlantPhotoStorage();

  late int _avatarIndex;
  late String? _photoPath;
  late WateringFrequency _frequency;

  /// Set once the user commits (save/remove) so [dispose] doesn't clean up a
  /// photo that is now owned by the persisted plant.
  bool _committed = false;

  @override
  void initState() {
    super.initState();
    final p = widget.plant;
    _nameController = TextEditingController(text: p.name);
    _typeController = TextEditingController(text: p.species ?? '');
    _notesController = TextEditingController(text: p.notes ?? '');
    _avatarIndex = p.avatarIndex;
    _photoPath = p.photoPath;
    _frequency = WateringFrequency.closestTo(p.wateringIntervalDays);
  }

  @override
  void dispose() {
    // If the user picked a new photo but backed out without saving, remove the
    // orphaned file. Never touch the plant's original persisted photo.
    if (!_committed &&
        _photoPath != null &&
        _photoPath != widget.plant.photoPath) {
      _photoStorage.delete(_photoPath);
    }
    _nameController.dispose();
    _typeController.dispose();
    _notesController.dispose();
    super.dispose();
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
      // Drop an intermediate unsaved pick, but keep the plant's original.
      if (previous != null && previous != widget.plant.photoPath) {
        await _photoStorage.delete(previous);
      }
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
    if (previous != null && previous != widget.plant.photoPath) {
      await _photoStorage.delete(previous);
    }
  }

  void _selectAvatar(int index) {
    final previous = _photoPath;
    setState(() {
      _avatarIndex = index;
      _photoPath = null;
    });
    if (previous != null && previous != widget.plant.photoPath) {
      _photoStorage.delete(previous);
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

    _committed = true;
    // The photo was replaced or removed: delete the original file. Missing files
    // degrade gracefully (the avatar shows), so this is safe even on failure.
    final original = widget.plant.photoPath;
    if (original != null && original != _photoPath) {
      _photoStorage.delete(original);
    }

    context.read<PlantBloc>().add(
      PlantUpdated(
        plant: widget.plant,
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
      ),
    );
    Navigator.of(context).pop();
  }

  void _remove() {
    _committed = true;
    // Clean up both the persisted photo and any unsaved replacement.
    _photoStorage.delete(widget.plant.photoPath);
    if (_photoPath != null && _photoPath != widget.plant.photoPath) {
      _photoStorage.delete(_photoPath);
    }
    context.read<PlantBloc>().add(PlantDeleted(widget.plant));
    // Pop the edit screen; the profile beneath detects the deletion and pops.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const BloomAppBar(showBack: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.safeMargin,
          BloomSpacing.base,
          BloomSpacing.safeMargin,
          BloomSpacing.sectionGap,
        ),
        children: [
          Center(
            child: Text(
              'Edit Plant Buddy',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: BloomPalette.primary,
              ),
            ),
          ),
          const SizedBox(height: BloomSpacing.sectionGap),

          const FieldLabel('Photo'),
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
            decoration: const InputDecoration(
              hintText: 'Give your buddy a name...',
            ),
          ),
          const SizedBox(height: BloomSpacing.sectionGap),

          const FieldLabel('Plant Type'),
          const SizedBox(height: 8),
          TextField(
            controller: _typeController,
            textCapitalization: TextCapitalization.words,
            maxLength: 30,
            decoration: const InputDecoration(hintText: 'e.g. Red Rose'),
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

          BloomButton(
            label: 'Save Changes',
            icon: Icons.save_rounded,
            variant: BloomButtonVariant.primaryContainer,
            onPressed: _save,
          ),
          const SizedBox(height: BloomSpacing.gutter),
          BloomButton(
            label: 'Remove from Garden',
            icon: Icons.delete_outline_rounded,
            variant: BloomButtonVariant.destructive,
            onPressed: _remove,
          ),
        ],
      ),
    );
  }
}
