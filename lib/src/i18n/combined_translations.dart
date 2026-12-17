import 'package:get/get.dart';

/// 将多份 Translations 合并为一份，按 locale 逐个 map 合并（后者覆盖前者相同 key）。
class CombinedTranslations extends Translations {
  final List<Translations> parts;

  CombinedTranslations(this.parts);

  @override
  Map<String, Map<String, String>> get keys {
    final Map<String, Map<String, String>> merged = {};
    for (final t in parts) {
      final map = t.keys;
      map.forEach((locale, kv) {
        merged.putIfAbsent(locale, () => <String, String>{});
        merged[locale]!.addAll(kv);
      });
    }
    return merged;
  }
}
