// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notesRepository)
final notesRepositoryProvider = NotesRepositoryProvider._();

final class NotesRepositoryProvider extends $FunctionalProvider<NotesRepository, NotesRepository, NotesRepository> with $Provider<NotesRepository> {
  NotesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NotesRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  NotesRepository create(Ref ref) {
    return notesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<NotesRepository>(value));
  }
}

String _$notesRepositoryHash() => r'b2817c90fbb5eb5af39d8f516295844ae4193f5b';

/// Manages persistent notes state via [NotesRepository] and [AsyncGuard].

@ProviderFor(NotesController)
final notesControllerProvider = NotesControllerProvider._();

/// Manages persistent notes state via [NotesRepository] and [AsyncGuard].
final class NotesControllerProvider extends $AsyncNotifierProvider<NotesController, List<NoteModel>> {
  /// Manages persistent notes state via [NotesRepository] and [AsyncGuard].
  NotesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesControllerHash();

  @$internal
  @override
  NotesController create() => NotesController();
}

String _$notesControllerHash() => r'929a0323fef6ea004f52ad28422cf28222da6486';

/// Manages persistent notes state via [NotesRepository] and [AsyncGuard].

abstract class _$NotesController extends $AsyncNotifier<List<NoteModel>> {
  FutureOr<List<NoteModel>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<NoteModel>>, List<NoteModel>>;
    final element =
        ref.element
            as $ClassProviderElement<AnyNotifier<AsyncValue<List<NoteModel>>, List<NoteModel>>, AsyncValue<List<NoteModel>>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
