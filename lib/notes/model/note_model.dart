import 'package:hive_ce/hive_ce.dart';
import 'package:notes_app/core/theme/app_colors.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';

part 'note_model.g.dart';

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  final String colorKey;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final bool isPinned;

  @HiveField(6)
  final DateTime updatedAt;

  NoteModel({
    required this.title,
    required this.content,
    required this.createdAt,
    this.colorKey = AppColors.tintDefault,
    this.category = 'Personal',
    this.isPinned = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  String get plainText => NoteContentParser.toPlainText(content);

  String get displayTitle => title.trim().isEmpty ? 'Untitled Note' : title.trim();

  NoteModel copyWith({String? title, String? content, DateTime? createdAt, String? colorKey, String? category, bool? isPinned, DateTime? updatedAt}) {
    return NoteModel(
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      colorKey: colorKey ?? this.colorKey,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
