import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/theme/app_colors.dart';

class NoteAppearanceSheet extends StatelessWidget {
  final String selectedColorKey;
  final String selectedCategory;
  final ValueChanged<String> onColorChanged;
  final ValueChanged<String> onCategoryChanged;

  const NoteAppearanceSheet({
    super.key,
    required this.selectedColorKey,
    required this.selectedCategory,
    required this.onColorChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paper Tint', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children:
                  AppColors.noteTintKeys.map((key) {
                    final color = AppColors.resolveNoteTint(key, theme.brightness);
                    final isSelected = key == selectedColorKey;
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label: 'Paper tint $key',
                      child: InkWell(
                        onTap: () {
                          onColorChanged(key);
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(color: isSelected ? colorScheme.primary : colorScheme.outline, width: isSelected ? 2.5 : 1.0),
                          ),
                          child: isSelected ? Icon(Icons.check_rounded, size: 20, color: colorScheme.primary) : null,
                        ),
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  AppConstants.defaultCategories.map((category) {
                    final isSelected = category == selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      showCheckmark: false,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        onCategoryChanged(category);
                        Navigator.of(context).pop();
                      },
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
