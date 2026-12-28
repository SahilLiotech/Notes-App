import 'package:flutter/foundation.dart';

enum AiNoteFormat {
  structured('Structured'),
  bulletPoints('Bullet Points'),
  meetingNotes('Meeting Notes'),
  studyGuide('Study Guide');

  final String label;
  const AiNoteFormat(this.label);
}

enum AiSummaryLength {
  brief('Brief (2-3 sentences)'),
  detailed('Key Takeaways');

  final String label;
  const AiSummaryLength(this.label);
}

@immutable
class AiNoteDraft {
  final String prompt;
  final String title;
  final String markdownContent;
  final AiNoteFormat format;

  const AiNoteDraft({required this.prompt, required this.title, required this.markdownContent, required this.format});
}
