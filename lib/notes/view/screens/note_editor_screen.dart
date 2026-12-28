import 'package:material_ui/material_ui.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/view/widgets/note_editor_pane.dart';

class NoteEditorScreen extends StatelessWidget {
  final NoteModel? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: NoteEditorPane(
          note: note,
          showBackButton: true,
          onDeleted: () {
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
