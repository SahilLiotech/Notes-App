import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/theme/app_colors.dart';
import 'package:notes_app/core/utils/date_formatter.dart';
import 'package:notes_app/notes/model/note_model.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final bool isSelected;
  final bool isCompactList;
  final bool isSearchMatch;
  final int animationIndex;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onMoreTap,
    this.isSelected = false,
    this.isCompactList = false,
    this.isSearchMatch = false,
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cardColor = AppColors.resolveNoteTint(note.colorKey, theme.brightness);
    final preview = note.plainText;
    final highlightBorder = isSelected || isSearchMatch;
    final cappedIndex = animationIndex > 6 ? 6 : animationIndex;

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 220 + (cappedIndex * 35)),
        curve: Curves.easeOutCubic,
        builder:
            (context, progress, child) => Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: Offset(0, (1.0 - progress) * 10.0),
                child: Transform.scale(scale: 0.96 + (progress * 0.04), child: child),
              ),
            ),
        child: Semantics(
          button: true,
          selected: isSelected,
          label: '${note.displayTitle}, ${note.category}',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: highlightBorder ? colorScheme.primary : colorScheme.outline, width: highlightBorder ? 1.8 : 1.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                onLongPress: onMoreTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Text(note.displayTitle, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: onMoreTap,
                            borderRadius: BorderRadius.circular(20),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                note.isPinned ? Icons.push_pin_rounded : Icons.more_horiz_rounded,
                                size: 18,
                                color: note.isPinned ? colorScheme.primary : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (preview.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          preview,
                          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                          maxLines: isCompactList ? 2 : 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormatter.formatRelative(note.updatedAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              note.category,
                              style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width featured spotlight card for the top pinned note.
class FeaturedPinnedNoteCard extends StatelessWidget {
  final NoteModel note;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;

  const FeaturedPinnedNoteCard({super.key, required this.note, required this.onTap, required this.onMoreTap, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cardColor = AppColors.resolveNoteTint(note.colorKey, theme.brightness);
    final lines = note.plainText.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).take(3).toList();

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.96, end: 1.0),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder:
            (context, value, child) => Opacity(opacity: ((value - 0.96) / 0.04).clamp(0.0, 1.0), child: Transform.scale(scale: value, child: child)),
        child: Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: isSelected ? colorScheme.primary : colorScheme.outline, width: isSelected ? 1.8 : 1.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onMoreTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: colorScheme.primary, borderRadius: BorderRadius.circular(11)),
                        child: Icon(Icons.push_pin_rounded, size: 17, color: colorScheme.onPrimary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.displayTitle,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pinned • ${DateFormatter.formatRelative(note.updatedAt)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onMoreTap,
                        tooltip: 'Note options',
                        icon: Icon(Icons.more_horiz_rounded, size: 20, color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  if (lines.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0) const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Container(width: 5, height: 5, decoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              lines[i],
                              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant, height: 1.35),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
