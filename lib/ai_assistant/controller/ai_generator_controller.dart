import 'package:notes_app/ai_assistant/model/ai_models.dart';
import 'package:notes_app/ai_assistant/repository/ai_repository.dart';
import 'package:notes_app/core/error/async_guard.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_generator_controller.g.dart';

@Riverpod(keepAlive: true)
AiRepository aiRepository(Ref ref) {
  return const AiRepository();
}

@riverpod
class AiGeneratorController extends _$AiGeneratorController with AsyncGuard<AiNoteDraft?> {
  @override
  FutureOr<AiNoteDraft?> build() => null;

  Future<void> generate({required String prompt, required AiNoteFormat format}) async {
    if (state.isLoading) return;
    await guard(() async {
      final repo = ref.read(aiRepositoryProvider);
      return repo.generateNote(prompt: prompt, format: format);
    });
  }

  void reset() {
    state = const AsyncData(null);
  }
}
