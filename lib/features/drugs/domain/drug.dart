class Drug {
  const Drug({
    required this.id,
    required this.genericName,
    required this.brandName,
    required this.classification,
    required this.nursingPoints,
    this.indications = '',
    this.commonEffects = '',
    this.seriousEffects = '',
  });

  final String id;
  final String genericName;
  final String brandName;
  final String classification;
  final String nursingPoints;
  final String indications;
  final String commonEffects;
  final String seriousEffects;

  String get displayName => brandName.isEmpty ? genericName : '$genericName ($brandName)';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'genericName': genericName,
      'brandName': brandName,
      'classification': classification,
      'nursingPoints': nursingPoints,
      'indications': indications,
      'commonEffects': commonEffects,
      'seriousEffects': seriousEffects,
    };
  }

  factory Drug.fromMap(Map<dynamic, dynamic> map) {
    return Drug(
      id: map['id'] as String,
      genericName: map['genericName'] as String,
      brandName: map['brandName'] as String,
      classification: map['classification'] as String,
      nursingPoints: map['nursingPoints'] as String,
      indications: (map['indications'] ?? '') as String,
      commonEffects: (map['commonEffects'] ?? '') as String,
      seriousEffects: (map['seriousEffects'] ?? '') as String,
    );
  }

  Drug copyWith({
    String? id,
    String? genericName,
    String? brandName,
    String? classification,
    String? nursingPoints,
    String? indications,
    String? commonEffects,
    String? seriousEffects,
  }) {
    return Drug(
      id: id ?? this.id,
      genericName: genericName ?? this.genericName,
      brandName: brandName ?? this.brandName,
      classification: classification ?? this.classification,
      nursingPoints: nursingPoints ?? this.nursingPoints,
      indications: indications ?? this.indications,
      commonEffects: commonEffects ?? this.commonEffects,
      seriousEffects: seriousEffects ?? this.seriousEffects,
    );
  }
}

