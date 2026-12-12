class StudySession {
  final String subject;
  final int durationSeconds;
  final DateTime completedAt;
  final int? focusRating;

  const StudySession({
    required this.subject,
    required this.durationSeconds,
    required this.completedAt,
    this.focusRating,
  });

  int get durationMinutes => (durationSeconds / 60).ceil();

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'durationSeconds': durationSeconds,
      'completedAt': completedAt.toIso8601String(),
      'focusRating': focusRating,
    };
  }

  factory StudySession.fromJson(Map<String, dynamic> json) {
    return StudySession(
      subject: json['subject'] as String,
      durationSeconds: json['durationSeconds'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
      focusRating: json['focusRating'] as int?,
    );
  }
}
