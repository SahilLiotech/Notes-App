// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_summarizer_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages AI note summarization state using [AsyncGuard].

@ProviderFor(AiSummarizerController)
final aiSummarizerControllerProvider = AiSummarizerControllerProvider._();

/// Manages AI note summarization state using [AsyncGuard].
final class AiSummarizerControllerProvider extends $AsyncNotifierProvider<AiSummarizerController, String?> {
  /// Manages AI note summarization state using [AsyncGuard].
  AiSummarizerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiSummarizerControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiSummarizerControllerHash();

  @$internal
  @override
  AiSummarizerController create() => AiSummarizerController();
}

String _$aiSummarizerControllerHash() => r'f0bc7c3e69957f9e413f90a0bac0b2a4515b6491';

/// Manages AI note summarization state using [AsyncGuard].

abstract class _$AiSummarizerController extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<String?>, String?>, AsyncValue<String?>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
