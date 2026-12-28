// ignore: deprecated_member_use
import 'package:flutter/material.dart' as fm;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:material_ui/material_ui.dart';

class NoteFormattingToolbar extends StatelessWidget {
  final QuillController controller;

  const NoteFormattingToolbar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final quillTheme = fm.ThemeData(
      useMaterial3: true,
      brightness: isDark ? fm.Brightness.dark : fm.Brightness.light,
      colorScheme:
          isDark
              ? fm.ColorScheme.dark(
                primary: colorScheme.primary,
                onPrimary: colorScheme.onPrimary,
                surface: colorScheme.surfaceContainerLowest,
                onSurface: colorScheme.onSurface,
                onSurfaceVariant: colorScheme.onSurface,
              )
              : fm.ColorScheme.light(
                primary: colorScheme.primary,
                onPrimary: colorScheme.onPrimary,
                surface: colorScheme.surfaceContainerLowest,
                onSurface: colorScheme.onSurface,
                onSurfaceVariant: colorScheme.onSurface,
              ),
      iconTheme: fm.IconThemeData(color: colorScheme.onSurface),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListenableBuilder(
          listenable: controller,
          builder:
              (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Undo',
                    onPressed: controller.hasUndo ? controller.undo : null,
                    icon: Icon(Icons.undo_rounded, size: 20, color: controller.hasUndo ? colorScheme.onSurface : colorScheme.onSurfaceVariant),
                  ),
                  IconButton(
                    tooltip: 'Redo',
                    onPressed: controller.hasRedo ? controller.redo : null,
                    icon: Icon(Icons.redo_rounded, size: 20, color: controller.hasRedo ? colorScheme.onSurface : colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
        ),
        fm.Theme(
          data: quillTheme,
          child: QuillSimpleToolbar(
            controller: controller,
            config: QuillSimpleToolbarConfig(
              showUndo: false,
              showRedo: false,
              showFontFamily: false,
              showFontSize: false,
              showHeaderStyle: false,
              showSubscript: false,
              showSuperscript: false,
              showSearchButton: false,
              showInlineCode: false,
              showAlignmentButtons: false,
              showDirection: false,
              showBackgroundColorButton: false,
              showColorButton: false,
              showLink: false,
              buttonOptions: QuillSimpleToolbarButtonOptions(
                base: QuillToolbarBaseButtonOptions(
                  iconTheme: QuillIconTheme(
                    iconButtonSelectedData: IconButtonData(
                      color: isDark ? fm.Colors.black : fm.Colors.white,
                      style: fm.IconButton.styleFrom(
                        backgroundColor: isDark ? fm.Colors.white : fm.Colors.black,
                        foregroundColor: isDark ? fm.Colors.black : fm.Colors.white,
                      ),
                    ),
                    iconButtonUnselectedData: IconButtonData(
                      color: isDark ? fm.Colors.white : fm.Colors.black,
                      style: fm.IconButton.styleFrom(foregroundColor: isDark ? fm.Colors.white : fm.Colors.black),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
