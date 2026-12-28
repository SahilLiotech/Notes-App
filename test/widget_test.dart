import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/theme/app_theme.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/repository/notes_repository.dart';
import 'package:notes_app/notes/view/screens/notes_home_screen.dart';
import 'package:toastification/toastification.dart';

void main() {
  late Directory tempDir;
  late Box<NoteModel> notesBox;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tempDir = await Directory.systemTemp.createTemp('notes_app_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteModelAdapter());
    }
    notesBox = await Hive.openBox<NoteModel>(AppConstants.notesBoxName);
  });

  setUp(() async {
    await notesBox.clear();
  });

  tearDownAll(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('NoteContentParser', () {
    test('extracts plain text from Quill Delta JSON', () {
      const deltaJson = r'[{"insert":"Hello Rich Note\n"}]';
      expect(NoteContentParser.toPlainText(deltaJson), 'Hello Rich Note');
      expect(NoteContentParser.wordCount(deltaJson), 3);
    });

    test('converts plain text to valid Quill Delta JSON and back', () {
      final json = NoteContentParser.plainTextToDeltaJson('Meeting summary');
      expect(json.startsWith('['), isTrue);
      expect(NoteContentParser.toPlainText(json), 'Meeting summary');
    });

    test('converts Markdown into rich Quill Delta JSON', () {
      const md = '# Sprint Plan\n\n- **Ship** v1\n- *Review* `tests`\n1. Deploy';
      final json = NoteContentParser.markdownToDeltaJson(md);
      final doc = NoteContentParser.toQuillDocument(json);
      final ops = doc.toDelta().toJson();

      expect(ops.any((op) => op['attributes']?['header'] == 1), isTrue);
      expect(ops.any((op) => op['attributes']?['bold'] == true), isTrue);
      expect(ops.any((op) => op['attributes']?['italic'] == true), isTrue);
      expect(ops.any((op) => op['attributes']?['code'] == true), isTrue);
      expect(ops.any((op) => op['attributes']?['list'] == 'bullet'), isTrue);
      expect(ops.any((op) => op['attributes']?['list'] == 'ordered'), isTrue);
      expect(NoteContentParser.toPlainText(json), isNot(contains('**')));
      expect(NoteContentParser.toPlainText(json), isNot(contains('# ')));
    });
  });

  group('NotesRepository', () {
    test('creates, updates, pins, and deletes notes in Hive', () async {
      final repo = NotesRepository(notesBox);
      final now = DateTime(2026, 12, 27, 10, 0);

      final created = await repo.createNote(
        NoteModel(title: 'Sprint Plan', content: NoteContentParser.plainTextToDeltaJson('Ship v1'), createdAt: now, category: 'Work'),
      );
      expect(repo.getAllNotes(), hasLength(1));
      expect(created.key, isA<int>());

      final key = created.key as int;
      final pinned = await repo.togglePin(created);
      expect(pinned.isPinned, isTrue);

      await repo.updateNote(key, pinned.copyWith(title: 'Sprint Plan v2'));
      expect(repo.getAllNotes().first.title, 'Sprint Plan v2');

      await repo.deleteNote(key);
      expect(repo.getAllNotes(), isEmpty);
    });
  });

  group('NotesHomeScreen adaptive UI', () {
    Widget buildTestApp({required Size size}) {
      return MediaQuery(
        data: MediaQueryData(size: size),
        child: ProviderScope(
          overrides: [notesRepositoryProvider.overrideWithValue(NotesRepository(notesBox))],
          child: ToastificationWrapper(
            child: MaterialApp(
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                FlutterQuillLocalizations.delegate,
              ],
              builder: (context, child) {
                // ignore: deprecated_member_use
                return MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink());
              },
              supportedLocales: const [Locale('en')],
              theme: AppTheme.light,
              home: const NotesHomeScreen(),
            ),
          ),
        ),
      );
    }

    testWidgets('renders empty state on mobile viewport', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildTestApp(size: const Size(390, 844)));
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('My Notes'), findsOneWidget);
      expect(find.text('No notes yet'), findsOneWidget);
      expect(find.text('New Note'), findsOneWidget);
    });

    testWidgets('renders split-view on tablet viewport', (tester) async {
      await tester.runAsync(() async {
        await notesBox.add(
          NoteModel(
            title: 'Architecture Notes',
            content: NoteContentParser.plainTextToDeltaJson('Feature-first layers'),
            createdAt: DateTime(2026, 12, 27),
            category: 'Work',
          ),
        );
      });

      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildTestApp(size: const Size(1024, 768)));
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Architecture Notes'), findsOneWidget);
      expect(find.text('Select a note to read or edit'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });
}
