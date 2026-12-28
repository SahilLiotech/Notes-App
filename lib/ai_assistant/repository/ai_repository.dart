import 'dart:async' show TimeoutException;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:notes_app/ai_assistant/model/ai_models.dart';
import 'package:notes_app/core/error/app_exception.dart';

class AiRepository {
  static const List<String> _fallbackModels = ['gemini-3.5-flash-lite'];
  static const Duration _requestTimeout = Duration(seconds: 25);

  const AiRepository();

  Future<AiNoteDraft> generateNote({required String prompt, required AiNoteFormat format}) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) {
      throw const AiServiceException('Please enter a topic or prompt first.');
    }

    final formatInstruction = switch (format) {
      AiNoteFormat.structured => 'Organize with a clear title on the first line, concise sections, and actionable details.',
      AiNoteFormat.bulletPoints => 'Organize as crisp, scannable bullet points grouped under short headings.',
      AiNoteFormat.meetingNotes => 'Format as meeting notes with Agenda, Key Discussion Points, Decisions, and Action Items.',
      AiNoteFormat.studyGuide => 'Format as a study guide with Core Concepts, Key Definitions, and Quick Review Questions.',
    };

    final fullPrompt = '''
Create a well-written note for the following request.
$formatInstruction
Do not include meta-commentary about being an AI. Start directly with the note content in clean Markdown.

Topic: $trimmed
''';

    final text = await _generateWithFallback(fullPrompt);
    return AiNoteDraft(prompt: trimmed, title: _deriveTitle(trimmed, text), markdownContent: text, format: format);
  }

  Future<String> summarizeNote({required String title, required String plainText, required AiSummaryLength length}) async {
    final trimmedContent = plainText.trim();
    if (trimmedContent.isEmpty) {
      throw const AiServiceException('This note has no text content to summarize.');
    }

    final lengthInstruction = switch (length) {
      AiSummaryLength.brief => 'Summarize the main idea and key outcome in 2 to 3 clear sentences.',
      AiSummaryLength.detailed => 'Provide a short overview sentence followed by 3 to 5 concise bulleted key takeaways.',
    };

    final prompt = '''
Summarize the following note accurately without inventing facts.
$lengthInstruction

Title: ${title.trim().isEmpty ? 'Untitled Note' : title.trim()}
Content:
$trimmedContent
''';

    return _generateWithFallback(prompt);
  }

  Future<String> _generateWithFallback(String prompt) async {
    Object? lastError;

    for (final modelName in _fallbackModels) {
      try {
        final model = FirebaseAI.googleAI().generativeModel(model: modelName);
        final response = await model.generateContent([Content.text(prompt)]).timeout(_requestTimeout);
        final text = response.text?.trim();
        if (text != null && text.isNotEmpty) {
          return text;
        }
        lastError = const AiServiceException('AI returned an empty response. Try rephrasing your prompt.');
      } on InvalidApiKey catch (e) {
        debugPrint('Firebase AI ($modelName) InvalidApiKey: ${e.message}');
        throw _mapError(e);
      } on ServiceApiNotEnabled catch (e) {
        debugPrint('Firebase AI ($modelName) ServiceApiNotEnabled: ${e.message}');
        throw _mapError(e);
      } on UnsupportedUserLocation catch (e) {
        debugPrint('Firebase AI ($modelName) UnsupportedUserLocation: ${e.message}');
        throw _mapError(e);
      } on QuotaExceeded catch (e) {
        debugPrint('Firebase AI ($modelName) QuotaExceeded: ${e.message}');
        throw _mapError(e);
      } on TimeoutException catch (e) {
        debugPrint('Firebase AI ($modelName) timed out');
        throw _mapError(e);
      } catch (e) {
        debugPrint('Firebase AI ($modelName) failed: $e');
        final raw = e.toString().toLowerCase();
        if (raw.contains('429') ||
            raw.contains('too many requests') ||
            raw.contains('quota') ||
            raw.contains('app check')) {
          throw _mapError(e);
        }
        lastError = e;
      }
    }

    throw _mapError(lastError);
  }

  AiServiceException _mapError(Object? error) {
    if (error is AiServiceException) return error;
    if (error is InvalidApiKey) {
      return AiServiceException('Invalid Firebase API key. Check your Firebase configuration.', cause: error);
    }
    if (error is ServiceApiNotEnabled) {
      return AiServiceException('Firebase AI Logic API is not enabled. Enable it in Firebase Console → AI Services → AI Logic.', cause: error);
    }
    if (error is UnsupportedUserLocation) {
      return AiServiceException('Gemini API is not available in your current region.', cause: error);
    }
    if (error is TimeoutException) {
      return AiServiceException(
        'AI request timed out. Make sure you ran with --dart-define-from-file=.env and have an active internet connection.',
        cause: error,
      );
    }
    if (error is QuotaExceeded) {
      return AiServiceException('Rate limit reached (Too Many Requests). Please wait ~30 seconds and try again.', cause: error);
    }
    if (error is ServerException) {
      return AiServiceException('AI service error: ${error.message}', cause: error);
    }
    if (error is FirebaseAIException) {
      return AiServiceException(error.message, cause: error);
    }
    if (error is FirebaseAISdkException) {
      return AiServiceException(error.message, cause: error);
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('network') || raw.contains('socket') || raw.contains('unavailable')) {
      return AiServiceException('Network unavailable. Check your connection and try again.', cause: error);
    }
    return AiServiceException('Unable to complete AI request: $error', cause: error);
  }

  String _deriveTitle(String prompt, String generatedMarkdown) {
    final firstLine = generatedMarkdown.split('\n').map((line) => line.trim()).firstWhere((line) => line.isNotEmpty, orElse: () => '');
    if (firstLine.startsWith('#')) {
      final heading = firstLine.replaceFirst(RegExp(r'^#+\s*'), '').trim();
      if (heading.isNotEmpty && heading.length <= 80) {
        return heading;
      }
    }
    return prompt.length <= 60 ? prompt : '${prompt.substring(0, 57)}...';
  }
}
