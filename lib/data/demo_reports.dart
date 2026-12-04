import '../models/board_models.dart';

List<ItemReport> sampleReports() {
  final now = DateTime.now();
  final examples = [
    (
      'airpods',
      'سماعات بيضاء بعلبتها',
      'سماعات لاسلكية في علبة بيضاء، اتلاقت على ترابيزة جنب الشباك.',
      ItemCategory.electronics,
      'المكتبة',
      'أبيض',
    ),
    (
      'bag',
      'شنطة ظهر كحلي',
      'شنطة ظهر قماش كحلي، فيها جيب أمامي وسوستة فضي.',
      ItemCategory.bags,
      'مبنى هندسة',
      'كحلي',
    ),
    (
      'keys',
      'مفاتيح بميدالية برتقالي',
      'حلقة مفاتيح صغيرة بميدالية برتقالية.',
      ItemCategory.keys,
      'الكافتيريا',
      'برتقالي',
    ),
    (
      'card',
      'كارنيه جامعي',
      'كارنيه اتلاقى بالقرب من بوابة الجامعة. البيانات مش منشورة حفاظًا على الخصوصية.',
      ItemCategory.cards,
      'البوابة الرئيسية',
      '',
    ),
  ];
  return [
    for (var i = 0; i < examples.length; i++)
      ItemReport(
        id: 'sample-${examples[i].$1}',
        ownerId: 'sample-owner-$i',
        kind: ReportKind.found,
        title: examples[i].$2,
        description: examples[i].$3,
        category: examples[i].$4,
        place: examples[i].$5,
        color: examples[i].$6,
        eventDate: now.subtract(Duration(hours: i * 5)),
        createdAt: now.subtract(Duration(hours: i * 5)),
        question: 'اذكر علامة مميزة غير مكتوبة في الإعلان.',
        isSample: true,
      ),
  ];
}
