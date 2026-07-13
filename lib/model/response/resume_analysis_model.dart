class SectionScoreModel {
  final int score;
  final int maxScore;
  final int percentage;
  final String grade;
  final String status;

  const SectionScoreModel({
    this.score = 0,
    this.maxScore = 20,
    this.percentage = 0,
    this.grade = 'F',
    this.status = 'needs_review',
  });

  factory SectionScoreModel.fromJson(Map<String, dynamic> json) {
    return SectionScoreModel(
      score: (json['score'] as num?)?.toInt() ?? 0,
      maxScore: (json['maxScore'] as num?)?.toInt() ?? 20,
      percentage: (json['percentage'] as num?)?.toInt() ?? 0,
      grade: json['grade'] ?? 'F',
      status: json['status'] ?? 'needs_review',
    );
  }
}

class SuggestionModel {
  final String message;
  final String section;
  final String severity;
  final String type;
  final String? fix;
  final bool atsImpact;

  const SuggestionModel({
    required this.message,
    this.section = 'general',
    this.severity = 'medium',
    this.type = 'improvement',
    this.fix,
    this.atsImpact = false,
  });

  factory SuggestionModel.fromJson(Map<String, dynamic> json) {
    return SuggestionModel(
      message: json['message'] ?? '',
      section: json['section'] ?? 'general',
      severity: json['severity'] ?? 'medium',
      type: json['type'] ?? 'improvement',
      fix: json['fix'],
      atsImpact: json['atsImpact'] ?? false,
    );
  }
}

class ResumeAnalysisModel {
  final String id;
  final String fileId;
  final String? fileName;
  final String? fileUrl;
  final String experienceLevel;
  final int overallScore;
  final int overallPercentage;
  final String overallGrade;
  final Map<String, SectionScoreModel> sectionScores;
  final List<SuggestionModel> suggestions;
  final String detectedRole;
  final String status;
  final String? errorMessage;
  final DateTime? createdAt;

  const ResumeAnalysisModel({
    required this.id,
    required this.fileId,
    this.fileName,
    this.fileUrl,
    this.experienceLevel = 'fresher',
    this.overallScore = 0,
    this.overallPercentage = 0,
    this.overallGrade = 'F',
    this.sectionScores = const {},
    this.suggestions = const [],
    this.detectedRole = '',
    this.status = 'processing',
    this.errorMessage,
    this.createdAt,
  });

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isProcessing => status == 'processing';

  factory ResumeAnalysisModel.fromJson(Map<String, dynamic> json) {
    String fileId = '';
    String? fileName;
    String? fileUrl;
    final rawFileId = json['fileId'];
    if (rawFileId is Map<String, dynamic>) {
      fileId = rawFileId['_id']?.toString() ?? '';
      fileName = rawFileId['originalName'];
      fileUrl = rawFileId['fileUrl'];
    } else if (rawFileId != null) {
      fileId = rawFileId.toString();
    }

    final sectionScoresJson =
        json['sectionScores'] as Map<String, dynamic>? ?? {};
    final sectionScores = <String, SectionScoreModel>{};
    sectionScoresJson.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        sectionScores[key] = SectionScoreModel.fromJson(value);
      }
    });

    final suggestionsJson = json['suggestions'] as List<dynamic>? ?? [];

    return ResumeAnalysisModel(
      id: json['_id']?.toString() ?? '',
      fileId: fileId,
      fileName: fileName,
      fileUrl: fileUrl,
      experienceLevel: json['experienceLevel'] ?? 'fresher',
      overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
      overallPercentage: (json['overallPercentage'] as num?)?.toInt() ?? 0,
      overallGrade: json['overallGrade'] ?? 'F',
      sectionScores: sectionScores,
      suggestions: suggestionsJson
          .whereType<Map<String, dynamic>>()
          .map((e) => SuggestionModel.fromJson(e))
          .toList(),
      detectedRole: json['detectedRole'] ?? '',
      status: json['status'] ?? 'processing',
      errorMessage: json['errorMessage'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
