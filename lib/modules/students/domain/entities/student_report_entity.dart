import 'package:equatable/equatable.dart';
import 'package:samy_mossad_assistant/modules/lectures/domain/entities/student_absence_entity.dart';

class AttendanceSummaryEntity extends Equatable {
  final int total;
  final int attended;
  final int notAttended;
  final int makeUp;

  const AttendanceSummaryEntity({
    this.total = 0,
    this.attended = 0,
    this.notAttended = 0,
    this.makeUp = 0,
  });

  @override
  List<Object?> get props => [total, attended, notAttended, makeUp];
}

class OnlineExamResultEntity extends Equatable {
  final int resultId;
  final int examId;
  final String examName;
  final String lessonName;
  final bool isCorrected;
  final int questionsCount;
  final num? score;
  final String? takenAt;
  final String? correctedAt;

  const OnlineExamResultEntity({
    required this.resultId,
    required this.examId,
    required this.examName,
    required this.lessonName,
    required this.isCorrected,
    required this.questionsCount,
    this.score,
    this.takenAt,
    this.correctedAt,
  });

  @override
  List<Object?> get props => [
    resultId,
    examId,
    examName,
    lessonName,
    isCorrected,
    questionsCount,
    score,
    takenAt,
    correctedAt,
  ];
}

class OnlineExamsSummaryEntity extends Equatable {
  final int total;
  final int corrected;
  final int notCorrected;

  const OnlineExamsSummaryEntity({
    this.total = 0,
    this.corrected = 0,
    this.notCorrected = 0,
  });

  @override
  List<Object?> get props => [total, corrected, notCorrected];
}

class StudentReportEntity extends Equatable {
  final AttendanceSummaryEntity attendanceSummary;
  final List<AbsenceLectureEntity> lectures;
  final OnlineExamsSummaryEntity onlineExamsSummary;
  final List<OnlineExamResultEntity> onlineExams;

  const StudentReportEntity({
    required this.attendanceSummary,
    required this.lectures,
    required this.onlineExamsSummary,
    required this.onlineExams,
  });

  @override
  List<Object?> get props => [
    attendanceSummary,
    lectures,
    onlineExamsSummary,
    onlineExams,
  ];
}
