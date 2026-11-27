import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/favourite_characters.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/field_label.dart';

/// The "Favourite character" chips on Create story; the chosen one becomes the story's hero (decision 042).
class FavouriteCharacterPicker extends StatelessWidget {
  const FavouriteCharacterPicker({
    super.key,
    required this.selected,
    required this.onPick,
  });

  /// The chosen character, e.g. 'Doraemon'; empty for none.
  final String selected;

  /// Called with the tapped character's name.
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('FAVOURITE CHARACTER AS HERO (OPTIONAL)'),
        Wrap(
          spacing: AppSizes.parentSpacing,
          runSpacing: AppSizes.parentSpacing,
          children: [
            for (final name in FavouriteCharacters.all)
              ChoicePill(
                label: name,
                isSelected: selected == name,
                onTap: () => onPick(name),
              ),
          ],
        ),
      ],
    );
  }
}
