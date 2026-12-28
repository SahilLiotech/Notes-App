// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_filter_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NotesFilterController)
final notesFilterControllerProvider = NotesFilterControllerProvider._();

final class NotesFilterControllerProvider extends $NotifierProvider<NotesFilterController, NotesFilterState> {
  NotesFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesFilterControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesFilterControllerHash();

  @$internal
  @override
  NotesFilterController create() => NotesFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesFilterState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<NotesFilterState>(value));
  }
}

String _$notesFilterControllerHash() => r'94f0062c2ba6ddad01141f7537051300c278b175';

abstract class _$NotesFilterController extends $Notifier<NotesFilterState> {
  NotesFilterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotesFilterState, NotesFilterState>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<NotesFilterState, NotesFilterState>, NotesFilterState, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Computes the filtered and sorted list of notes (pinned notes always first).

@ProviderFor(filteredNotes)
final filteredNotesProvider = FilteredNotesProvider._();

/// Computes the filtered and sorted list of notes (pinned notes always first).

final class FilteredNotesProvider extends $FunctionalProvider<List<NoteModel>, List<NoteModel>, List<NoteModel>> with $Provider<List<NoteModel>> {
  /// Computes the filtered and sorted list of notes (pinned notes always first).
  FilteredNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredNotesHash();

  @$internal
  @override
  $ProviderElement<List<NoteModel>> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  List<NoteModel> create(Ref ref) {
    return filteredNotes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NoteModel> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<List<NoteModel>>(value));
  }
}

String _$filteredNotesHash() => r'e171d060abb27ce00ae79265ddb25dc5370398c6';

/// Returns `All` plus default and user-created categories.

@ProviderFor(availableCategories)
final availableCategoriesProvider = AvailableCategoriesProvider._();

/// Returns `All` plus default and user-created categories.

final class AvailableCategoriesProvider extends $FunctionalProvider<List<String>, List<String>, List<String>> with $Provider<List<String>> {
  /// Returns `All` plus default and user-created categories.
  AvailableCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableCategoriesHash();

  @$internal
  @override
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    return availableCategories(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<List<String>>(value));
  }
}

String _$availableCategoriesHash() => r'f323c1c052edcea1d21c1257c0aaf1998612652e';
