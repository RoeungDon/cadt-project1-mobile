import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import '../utils/strings.dart';

/// km or en. Tenants start in Khmer, like the web portal.
class LangNotifier extends Notifier<String> {
  @override
  String build() {
    StorageService.readLang().then((saved) {
      if (saved == 'en' || saved == 'km') state = saved!;
    });
    return 'km';
  }

  void set(String lang) {
    state = lang;
    StorageService.saveLang(lang);
  }
}

final langProvider = NotifierProvider<LangNotifier, String>(LangNotifier.new);

/// t('portal.balance') or t('portal.noticeGiven', {'date': ..., 'days': 30})
class Translator {
  final String lang;
  const Translator(this.lang);

  String call(String key, [Map<String, Object?> params = const {}]) {
    var text = kStrings[lang]?[key] ?? kStrings['en']?[key] ?? key;
    params.forEach(
      (name, value) => text = text.replaceAll('{$name}', '${value ?? ''}'),
    );
    return text;
  }
}

final trProvider = Provider<Translator>(
  (ref) => Translator(ref.watch(langProvider)),
);
