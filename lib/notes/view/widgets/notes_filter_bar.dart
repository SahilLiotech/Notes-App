import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/controller/notes_filter_controller.dart';
import 'package:notes_app/notes/view/widgets/peeking_mascot.dart';

class NotesFilterBar extends ConsumerStatefulWidget {
  final Animation<double>? entranceAnimation;
  final bool skipMascotEntry;

  const NotesFilterBar({super.key, this.entranceAnimation, this.skipMascotEntry = false});

  @override
  ConsumerState<NotesFilterBar> createState() => _NotesFilterBarState();
}

class _NotesFilterBarState extends ConsumerState<NotesFilterBar> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<bool> _hasQuery = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _searchController.dispose();
    _hasQuery.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _hasQuery.value = value.isNotEmpty;
    ref.read(notesFilterControllerProvider.notifier).setSearchQuery(value);
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final categories = ref.watch(availableCategoriesProvider);
    final selectedCategory = ref.watch(notesFilterControllerProvider.select((s) => s.selectedCategory));
    final totalCount = ref.watch(notesControllerProvider.select((s) => s.value?.length ?? 0));

    final searchProgress =
        widget.entranceAnimation != null
            ? CurvedAnimation(parent: widget.entranceAnimation!, curve: const Interval(0.08, 0.56, curve: Curves.easeOutCubic))
            : null;
    final pillsProgress =
        widget.entranceAnimation != null
            ? CurvedAnimation(parent: widget.entranceAnimation!, curve: const Interval(0.22, 0.74, curve: Curves.easeOutCubic))
            : null;

    Widget searchField = TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search your notes...',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: colorScheme.onSurfaceVariant),
        suffixIcon: ValueListenableBuilder<bool>(
          valueListenable: _hasQuery,
          builder:
              (context, hasText, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child)),
                child:
                    hasText
                        ? IconButton(
                          key: const ValueKey('clear_search'),
                          onPressed: _clearSearch,
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                        : const SizedBox.shrink(key: ValueKey('no_clear_search')),
              ),
        ),
      ),
    );

    if (searchProgress != null) {
      searchField = AnimatedBuilder(
        animation: searchProgress,
        builder:
            (context, child) => Opacity(
              opacity: searchProgress.value,
              child: Transform.translate(offset: Offset(0, (1.0 - searchProgress.value) * 16.0), child: child),
            ),
        child: searchField,
      );
    }

    Widget categoryList = SizedBox(
      height: 44,
      child: ShaderMask(
        shaderCallback:
            (bounds) => const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0.0, 0.93, 1.0],
            ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 28, 0),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = category == selectedCategory;
            final showCount = category == AppConstants.categoryAll && totalCount > 0;

            return Material(
              color: isSelected ? colorScheme.primary : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  ref.read(notesFilterControllerProvider.notifier).setCategory(category);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        category,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 13,
                          color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      if (showCount) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? colorScheme.onPrimary.withValues(alpha: 0.18) : colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$totalCount',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    if (pillsProgress != null) {
      categoryList = AnimatedBuilder(
        animation: pillsProgress,
        builder:
            (context, child) => Opacity(
              opacity: pillsProgress.value,
              child: Transform.translate(offset: Offset(0, (1.0 - pillsProgress.value) * 14.0), child: child),
            ),
        child: categoryList,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 36, 16, 12),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: -42,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _hasQuery,
                  builder: (context, hasText, _) => PeekingMascot(isSearching: hasText, skipEntryAnimation: widget.skipMascotEntry),
                ),
              ),
              searchField,
            ],
          ),
        ),
        categoryList,
      ],
    );
  }
}
