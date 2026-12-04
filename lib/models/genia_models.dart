import 'board_models.dart';

const defaultGeniaModel = 'gemini-3.5-flash-lite';

class GeniaCredential {
  const GeniaCredential({required this.key, required this.project});
  final String key, project;
  factory GeniaCredential.fromJson(Map<String, dynamic> json) =>
      GeniaCredential(
        key: json['key'] as String,
        project: json['project'] as String,
      );
  Map<String, dynamic> toJson() => {'key': key, 'project': project};
}

class GeniaSettings {
  const GeniaSettings({
    this.model = defaultGeniaModel,
    this.credentials = const [],
  });
  final String model;
  final List<GeniaCredential> credentials;
  bool get configured => credentials.isNotEmpty;
  factory GeniaSettings.fromJson(Map<String, dynamic> json) => GeniaSettings(
    model: json['model'] as String? ?? defaultGeniaModel,
    credentials: (json['credentials'] as List? ?? [])
        .map(
          (j) => GeniaCredential.fromJson(Map<String, dynamic>.from(j as Map)),
        )
        .toList(),
  );
  Map<String, dynamic> toJson() => {
    'model': model,
    'credentials': credentials.map((c) => c.toJson()).toList(),
  };
}

class GeniaHit {
  const GeniaHit(this.reportId, this.reasons);
  final String reportId;
  final List<String> reasons;
  ItemReport? resolve(List<ItemReport> reports) =>
      reports.where((r) => r.id == reportId && r.open).firstOrNull;
}

class GeniaSearchResult {
  const GeniaSearchResult(this.query, this.hits, this.scanned, this.keySlot);
  final String query;
  final List<GeniaHit> hits;
  final int scanned, keySlot;
}
