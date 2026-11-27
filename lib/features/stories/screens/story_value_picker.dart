import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/story_values.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/field_label.dart';

/// The "Or pick a value" chips on Create story; tap a chip again to remove it (design p7, FR-STORY-01).
class StoryValuePicker extends StatelessWidget {
  const StoryValuePicker({
    super.key,
    required this.selected,
    required this.onPick,
  });

  /// The chosen value, e.g. 'Sharing'; empty for none.
  final String selected;

  /// Called with the tapped value.
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('OR PICK A VALUE'),
        Wrap(
          spacing: AppSizes.parentSpacing,
          runSpacing: AppSizes.parentSpacing,
          children: [
            for (final value in StoryValues.all)
              ChoicePill(
                label: value,
                isSelected: selected == value,
                onTap: () => onPick(value),
              ),
          ],
        ),
      ],
    );
  }
}
