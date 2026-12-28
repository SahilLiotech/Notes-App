import 'package:notes_app/core/error/app_exception.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  const ShareService();

  Future<void> shareNote({required String title, required String rawContent}) async {
    try {
      final plainText = NoteContentParser.toPlainText(rawContent);
      final resolvedTitle = title.trim().isEmpty ? 'Untitled Note' : title.trim();
      final shareText = plainText.isEmpty ? resolvedTitle : '$resolvedTitle\n\n$plainText';

      await SharePlus.instance.share(ShareParams(text: shareText, subject: resolvedTitle));
    } catch (e) {
      throw ExportException('Unable to share note.', cause: e);
    }
  }
}
