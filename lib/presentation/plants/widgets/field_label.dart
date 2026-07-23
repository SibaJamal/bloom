import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';

/// A small bold label that sits above a form field, matching the Add / Edit
/// screen styling.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: BloomPalette.onSurface,
        ),
      ),
    );
  }
}
