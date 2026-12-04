enum ReportKind { lost, found }

enum ItemCategory { electronics, bags, cards, keys, books, clothing, other }

const categoryNames = <ItemCategory, String>{
  ItemCategory.electronics: 'إلكترونيات',
  ItemCategory.bags: 'شنط ومحافظ',
  ItemCategory.cards: 'بطاقات وكارنيهات',
  ItemCategory.keys: 'مفاتيح',
  ItemCategory.books: 'كتب وأدوات',
  ItemCategory.clothing: 'ملابس',
  ItemCategory.other: 'أخرى',
};
const campusPlaces = [
  'كل الجامعة',
  'المكتبة',
  'مبنى هندسة',
  'مبنى تجارة',
  'الكافتيريا',
  'المدرجات',
  'الملاعب',
  'البوابة الرئيسية',
  'أخرى',
];

class ItemReport {
  const ItemReport({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.title,
    required this.description,
    required this.category,
    required this.place,
    required this.eventDate,
    required this.createdAt,
    this.color = '',
    this.status = 'open',
    this.photo,
    this.question = '',
    this.isSample = false,
  });
  final String id, ownerId, title, description, place, color, status, question;
  final ReportKind kind;
  final ItemCategory category;
  final DateTime eventDate, createdAt;
  final String? photo;
  final bool isSample;
  bool get open => status == 'open';
  String get kindLabel => kind == ReportKind.lost ? 'مفقود' : 'موجود';
  String get statusLabel => switch (status) {
    'returned' => 'تم التسليم',
    'reserved' => 'بانتظار التسليم',
    'closed' => 'مغلق',
    _ => 'نشط',
  };
  ItemReport withStatus(String value) =>
      ItemReport.fromJson({...toJson(), 'status': value});
  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'kind': kind.name,
    'title': title,
    'description': description,
    'category': category.name,
    'place': place,
    'color': color,
    'status': status,
    'question': question,
    'photo': photo,
    'event_date': eventDate.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'is_sample': isSample,
  };
  factory ItemReport.fromJson(Map<String, dynamic> j) => ItemReport(
    id: j['id'] as String,
    ownerId: j['owner_id'] as String,
    kind: ReportKind.values.byName(j['kind'] as String),
    title: j['title'] as String,
    description: j['description'] as String,
    category: ItemCategory.values.byName(j['category'] as String),
    place: j['place'] as String,
    eventDate: DateTime.parse(j['event_date'] as String),
    createdAt: DateTime.parse(j['created_at'] as String),
    color: j['color'] as String? ?? '',
    status: j['status'] as String? ?? 'open',
    question: j['question'] as String? ?? '',
    photo: j['photo'] as String?,
    isSample: j['is_sample'] == true,
  );
}

class OwnershipClaim {
  const OwnershipClaim({
    required this.id,
    required this.reportId,
    required this.claimantId,
    required this.claimantName,
    required this.answer,
    required this.contact,
    required this.createdAt,
    this.status = 'pending',
    this.message = '',
  });
  final String id,
      reportId,
      claimantId,
      claimantName,
      answer,
      contact,
      status,
      message;
  final DateTime createdAt;
  OwnershipClaim withStatus(String value, String response) =>
      OwnershipClaim.fromJson({
        ...toJson(),
        'status': value,
        'message': response,
      });
  String get statusLabel => switch (status) {
    'approved' => 'اتفقوا على التسليم',
    'rejected' => 'لم يتم قبول الطلب',
    'returned' => 'تم الاستلام',
    'closed' => 'أُغلق البلاغ',
    _ => 'بانتظار المراجعة',
  };
  Map<String, dynamic> toJson() => {
    'id': id,
    'report_id': reportId,
    'claimant_id': claimantId,
    'claimant_name': claimantName,
    'answer': answer,
    'contact': contact,
    'status': status,
    'message': message,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
  factory OwnershipClaim.fromJson(Map<String, dynamic> j) => OwnershipClaim(
    id: j['id'] as String,
    reportId: j['report_id'] as String,
    claimantId: j['claimant_id'] as String,
    claimantName: j['claimant_name'] as String,
    answer: j['answer'] as String,
    contact: j['contact'] as String,
    createdAt: DateTime.parse(j['created_at'] as String),
    status: j['status'] as String? ?? 'pending',
    message: j['message'] as String? ?? '',
  );
}

class ItemMatch {
  const ItemMatch(
    this.sourceId,
    this.targetId,
    this.score,
    this.reasons, {
    this.ai = false,
  });
  final String sourceId, targetId;
  final double score;
  final List<String> reasons;
  final bool ai;
  String get key => '$sourceId:$targetId';
  factory ItemMatch.fromJson(Map<String, dynamic> j) => ItemMatch(
    j['source_id'] as String,
    j['target_id'] as String,
    (j['score'] as num).toDouble(),
    (j['reasons'] as List).cast<String>(),
    ai: j['ai'] == true,
  );
}
