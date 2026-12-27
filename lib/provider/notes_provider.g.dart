// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Persistent notes list, category filter, and layout mode backed by Hive CE.

@ProviderFor(Notes)
final notesProvider = NotesProvider._();

/// Persistent notes list, category filter, and layout mode backed by Hive CE.
final class NotesProvider extends $NotifierProvider<Notes, NotesState> {
  /// Persistent notes list, category filter, and layout mode backed by Hive CE.
  NotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesHash();

  @$internal
  @override
  Notes create() => Notes();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesState>(value),
    );
  }
}

String _$notesHash() => r'8f6982ab738626481630e2859bf4a2bb1e66d560';

/// Persistent notes list, category filter, and layout mode backed by Hive CE.

abstract class _$Notes extends $Notifier<NotesState> {
  NotesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotesState, NotesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotesState, NotesState>,
              NotesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Transient state for [AddNotesScreen], automatically disposed on close.

@ProviderFor(NoteEditor)
final noteEditorProvider = NoteEditorProvider._();

/// Transient state for [AddNotesScreen], automatically disposed on close.
final class NoteEditorProvider
    extends $NotifierProvider<NoteEditor, NoteEditorState> {
  /// Transient state for [AddNotesScreen], automatically disposed on close.
  NoteEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteEditorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteEditorHash();

  @$internal
  @override
  NoteEditor create() => NoteEditor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoteEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoteEditorState>(value),
    );
  }
}

String _$noteEditorHash() => r'1f0c6cd68ca9f76de3960ad39aa432f1ca908ed3';

/// Transient state for [AddNotesScreen], automatically disposed on close.

abstract class _$NoteEditor extends $Notifier<NoteEditorState> {
  NoteEditorState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoteEditorState, NoteEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoteEditorState, NoteEditorState>,
              NoteEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Transient state for AI bottom sheets, automatically disposed on close.

@ProviderFor(AiTools)
final aiToolsProvider = AiToolsProvider._();

/// Transient state for AI bottom sheets, automatically disposed on close.
final class AiToolsProvider extends $NotifierProvider<AiTools, AiToolsState> {
  /// Transient state for AI bottom sheets, automatically disposed on close.
  AiToolsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiToolsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiToolsHash();

  @$internal
  @override
  AiTools create() => AiTools();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiToolsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiToolsState>(value),
    );
  }
}

String _$aiToolsHash() => r'3ba562a0cc5630fdfd0063e36844947230f8b8d4';

/// Transient state for AI bottom sheets, automatically disposed on close.

abstract class _$AiTools extends $Notifier<AiToolsState> {
  AiToolsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AiToolsState, AiToolsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AiToolsState, AiToolsState>,
              AiToolsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
