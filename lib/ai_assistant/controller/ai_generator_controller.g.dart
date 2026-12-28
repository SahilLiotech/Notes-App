// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_generator_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aiRepository)
final aiRepositoryProvider = AiRepositoryProvider._();

final class AiRepositoryProvider extends $FunctionalProvider<AiRepository, AiRepository, AiRepository> with $Provider<AiRepository> {
  AiRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AiRepository create(Ref ref) {
    return aiRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AiRepository>(value));
  }
}

String _$aiRepositoryHash() => r'37494c0b4f40bf9c7c208f50f389094056141622';

/// Manages AI note generation state using [AsyncGuard].

@ProviderFor(AiGeneratorController)
final aiGeneratorControllerProvider = AiGeneratorControllerProvider._();

/// Manages AI note generation state using [AsyncGuard].
final class AiGeneratorControllerProvider extends $AsyncNotifierProvider<AiGeneratorController, AiNoteDraft?> {
  /// Manages AI note generation state using [AsyncGuard].
  AiGeneratorControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiGeneratorControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiGeneratorControllerHash();

  @$internal
  @override
  AiGeneratorController create() => AiGeneratorController();
}

String _$aiGeneratorControllerHash() => r'a3604e7d665e4fd62eaed570ff5178469278881c';

/// Manages AI note generation state using [AsyncGuard].

abstract class _$AiGeneratorController extends $AsyncNotifier<AiNoteDraft?> {
  FutureOr<AiNoteDraft?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AiNoteDraft?>, AiNoteDraft?>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<AiNoteDraft?>, AiNoteDraft?>, AsyncValue<AiNoteDraft?>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
