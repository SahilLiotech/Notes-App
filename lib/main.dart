import 'package:device_preview_minus/device_preview_minus.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/theme/app_theme.dart';
import 'package:notes_app/core/theme/theme_controller.dart';
import 'package:notes_app/firebase_options.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/view/screens/splash_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:toastification/toastification.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  const debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');
  await FirebaseAppCheck.instance.activate(
    providerAndroid:
        !kReleaseMode || debugToken.isNotEmpty
            ? AndroidDebugProvider(debugToken: debugToken.isNotEmpty ? debugToken : null)
            : const AndroidPlayIntegrityProvider(),
    providerApple:
        !kReleaseMode || debugToken.isNotEmpty
            ? AppleDebugProvider(debugToken: debugToken.isNotEmpty ? debugToken : null)
            : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );

  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  Hive.registerAdapter(NoteModelAdapter());
  await Hive.openBox<NoteModel>(AppConstants.notesBoxName);

  runApp(DevicePreview(enabled: !kReleaseMode, builder: (context) => const ProviderScope(child: NotesApp())));
}

class NotesApp extends ConsumerWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);

    return ToastificationWrapper(
      child: MaterialApp(
        locale: DevicePreview.locale(context),
        builder: (context, child) {
          final previewChild = DevicePreview.appBuilder(context, child);
          // Temporary bridge for legacy packages still importing package:flutter/material.dart
          // (flutter_quill, flutter_markdown_plus, toastification, device_preview_minus).
          // ignore: deprecated_member_use
          return MaterialUiCompatibilityBridge(child: previewChild);
        },
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, FlutterQuillLocalizations.delegate],
        supportedLocales: const [Locale('en')],
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: const SplashScreen(),
      ),
    );
  }
}
