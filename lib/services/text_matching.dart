import '../models/board_models.dart';

String normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه');

Set<String> itemTokens(String value) {
  var text = normalize(value);
  const aliases = {
    'laptop': 'لابتوب',
    'لاب توب': 'لابتوب',
    'حاسوب': 'لابتوب',
    'headphones': 'سماعات',
    'earbuds': 'سماعات',
    'ايربودز': 'سماعات',
    'wallet': 'محفظه',
    'backpack': 'شنطه',
    'حقيبه': 'شنطه',
    'bag': 'شنطه',
    'phone': 'موبايل',
    'هاتف': 'موبايل',
    'keys': 'مفتاح',
    'مفاتيح': 'مفتاح',
    'black': 'اسود',
    'blue': 'ازرق',
    'white': 'ابيض',
    'red': 'احمر',
    'library': 'المكتبه',
    'card': 'كارنيه',
  };
  for (final entry in aliases.entries) {
    text = text.replaceAll(
      RegExp('(?<![a-z])${RegExp.escape(entry.key)}(?![a-z])'),
      entry.value,
    );
  }
  const stop = {
    'في',
    'من',
    'علي',
    'عند',
    'انا',
    'لقيت',
    'ضاعت',
    'ضاع',
    'the',
    'a',
    'at',
    'my',
    'lost',
    'found',
  };
  return text
      .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
      .where((t) => t.length > 1 && !stop.contains(t))
      .toSet();
}

/// A transparent offline ranking, never a probability or ownership decision.
List<ItemMatch> rankMatches(List<ItemReport> reports, String ownerId) {
  final result = <ItemMatch>[];
  for (final source in reports.where((r) => r.ownerId == ownerId && r.open)) {
    for (final target in reports.where(
      (r) => r.ownerId != ownerId && r.open && r.kind != source.kind,
    )) {
      if (source.category != target.category &&
          source.category != ItemCategory.other &&
          target.category != ItemCategory.other) {
        continue;
      }
      final a = itemTokens('${source.title} ${source.description}');
      final b = itemTokens('${target.title} ${target.description}');
      final shared = a.intersection(b).length;
      final reasons = <String>[];
      var score =
          source.category == target.category &&
              source.category != ItemCategory.other
          ? .3
          : 0.0;
      if (score > 0) reasons.add('نفس نوع الغرض');
      if (shared > 0) {
        score += .35 * shared / (a.length < b.length ? a.length : b.length);
        reasons.add('كلمات متقاربة في الوصف');
      }
      if (source.place == target.place && source.place != 'أخرى') {
        score += .2;
        reasons.add('نفس المكان');
      }
      if (source.color.isNotEmpty &&
          normalize(source.color) == normalize(target.color)) {
        score += .1;
        reasons.add('نفس اللون');
      }
      final days = source.eventDate.difference(target.eventDate).inDays.abs();
      if (days <= 3) {
        score += .05;
        reasons.add('توقيت قريب');
      }
      if (score >= .45 && days <= 45) {
        result.add(ItemMatch(source.id, target.id, score.clamp(0, 1), reasons));
      }
    }
  }
  result.sort((a, b) {
    final c = b.score.compareTo(a.score);
    return c == 0 ? a.key.compareTo(b.key) : c;
  });
  return result;
}
