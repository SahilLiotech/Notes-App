import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../provider/notes_provider.dart';

class SortMenuWidget extends ConsumerWidget {
  const SortMenuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: PopupMenuButton(
        child: const Icon(Icons.sort, color: Color(0xFF6C63FF)),

        itemBuilder: (context) {
          return [
            PopupMenuItem(
              value: 'Old to New',
              child: Text(
                'Old to New',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              ),
            ),
            PopupMenuItem(
              value: 'New to Old',
              child: Text(
                'New to Old',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              ),
            ),
          ];
        },
        onSelected: (value) {
          ref.read(notesProvider.notifier).sortNotesByDate(value);
        },
      ),
    );
  }
}
