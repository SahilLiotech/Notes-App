import 'package:notes_app/ai_assistant/controller/ai_generator_controller.dart';
import 'package:notes_app/ai_assistant/model/ai_models.dart';
import 'package:notes_app/core/error/async_guard.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_summarizer_controller.g.dart';

@riverpod
class AiSummarizerController extends _$AiSummarizerController with AsyncGuard<String?> {
  @override
  FutureOr<String?> build() => null;

  Future<void> summarize({required String title, required String plainText, required AiSummaryLength length}) async {
    if (state.isLoading) return;
    await guard(() async {
      final repo = ref.read(aiRepositoryProvider);
      return repo.summarizeNote(title: title, plainText: plainText, length: length);
    });
  }

  void reset() {
    state = const AsyncData(null);
  }
}
