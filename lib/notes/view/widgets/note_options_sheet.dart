import 'package:material_ui/material_ui.dart';
import 'package:notes_app/notes/model/note_model.dart';

enum NoteOptionAction { pin, summarize, share, exportPdf, delete }

/// Modal action sheet for a note (Pin, Summarize, Share, Export PDF, Delete).
class NoteOptionsSheet extends StatelessWidget {
  final NoteModel note;

  const NoteOptionsSheet({super.key, required this.note});

  static Future<NoteOptionAction?> show(BuildContext context, {required NoteModel note}) {
    return showModalBottomSheet<NoteOptionAction>(context: context, builder: (context) => NoteOptionsSheet(note: note));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(note.displayTitle, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const Divider(),
            _OptionTile(
              icon: note.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
              label: note.isPinned ? 'Unpin note' : 'Pin to top',
              onTap: () => Navigator.of(context).pop(NoteOptionAction.pin),
            ),
            _OptionTile(icon: Icons.summarize_outlined, label: 'Summarize note', onTap: () => Navigator.of(context).pop(NoteOptionAction.summarize)),
            _OptionTile(icon: Icons.ios_share_rounded, label: 'Share note', onTap: () => Navigator.of(context).pop(NoteOptionAction.share)),
            _OptionTile(
              icon: Icons.picture_as_pdf_outlined,
              label: 'Export as PDF',
              onTap: () => Navigator.of(context).pop(NoteOptionAction.exportPdf),
            ),
            const Divider(),
            _OptionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Delete note',
              color: colorScheme.error,
              onTap: () => Navigator.of(context).pop(NoteOptionAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _OptionTile({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;
    return ListTile(
      leading: Icon(icon, size: 20, color: effectiveColor),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: effectiveColor)),
      onTap: onTap,
    );
  }
}
