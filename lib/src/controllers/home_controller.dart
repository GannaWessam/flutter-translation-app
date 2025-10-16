import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dartx/dartx.dart';
import '../models/translation.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class HomeController extends GetxController {
  final text = ''.obs;
  final from = 'en'.obs;
  final to = 'it'.obs;

  final isLoading = false.obs;
  final translated = ''.obs;
  final matches = <String>[].obs;
  final suggestions = <String>[].obs;

  final _api = ApiService();
  final _storage = StorageService();

  // Controllers
  final TextEditingController textController = TextEditingController();
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _storage.init();

    debounce(text, (_) => _suggestSimilar(),
        time: const Duration(milliseconds: 120));

    // Initial values
    textController.text = text.value;
    fromController.text = from.value;
    toController.text = to.value;

    // Listeners to sync text fields → Rx values
    textController.addListener(() {
      final v = textController.text;
      if (v != text.value) text.value = v;
    });
    fromController.addListener(() {
      final v = fromController.text.trim();
      if (v != from.value) from.value = v;
    });
    toController.addListener(() {
      final v = toController.text.trim();
      if (v != to.value) to.value = v;
    });

    // React to Rx updates → text fields
    ever<String>(text, (v) {
      if (textController.text != v) {
        _setControllerTextKeepingCursorAtEnd(textController, v);
      }
    });
    ever<String>(from, (v) {
      if (fromController.text != v) {
        _setControllerTextKeepingCursorAtEnd(fromController, v);
      }
    });
    ever<String>(to, (v) {
      if (toController.text != v) {
        _setControllerTextKeepingCursorAtEnd(toController, v);
      }
    });
  }

  @override
  void onClose() {
    textController.dispose();
    fromController.dispose();
    toController.dispose();
    super.onClose();
  }

  Future<void> translateWithMatches() async {
    final query = text.value.trim();
    if (query.isEmpty) return;

    final cached = _storage.get(query, from.value, to.value);
    if (cached != null) {
      translated.value = cached.translatedText;
      matches.assignAll(cached.matches);
      return;
    }

    isLoading.value = true;
    try {
      final res = await _api.getTranslationWithMatches(
        query: query,
        from: from.value,
        to: to.value,
      );
      translated.value = res.translatedText;
      matches.assignAll(res.matches);

      final t = Translation(
        query: query,
        fromLang: from.value,
        toLang: to.value,
        translatedText: res.translatedText,
        matches: res.matches,
      );
      await _storage.save(t);
    } finally {
      isLoading.value = false;
    }
  }

  void swapLanguages() {
    final f = from.value;
    from.value = to.value;
    to.value = f;
  }

  void _setControllerTextKeepingCursorAtEnd(
      TextEditingController controller, String value) {
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
      composing: TextRange.empty,
    );
  }

  void _suggestSimilar() {
    final q = text.value.trim().toLowerCase();
    if (q.isEmpty) {
      suggestions.clear();
      return;
    }

    final stem = _stem(q);
    final all = _storage.all();
    final related = <String>{};

    for (final t in all) {
      final s = _stem(t.query.toLowerCase());
      if (s == stem) related.add(t.query);
    }

    related.addAll({
      if (q.endsWith('ing')) q.removeSuffix('ing'),
      if (q.endsWith('ed')) q.removeSuffix('ed'),
      if (q.endsWith('er')) q.removeSuffix('er'),
      if (!q.endsWith('ing')) '${q}ing',
      if (!q.endsWith('ed')) '${q}ed',
      if (!q.endsWith('er')) '${q}er',
    }.whereNotNull());

    suggestions.assignAll(related.take(10));
  }

  String _stem(String word) {
    for (final s in const ['ing', 'ed', 'er', 'es', 's']) {
      if (word.endsWith(s) && word.length > s.length + 2) {
        return word.removeSuffix(s);
      }
    }
    return word;
  }
}
