import 'package:samy_mossad_assistant/modules/lectures/data_source/models/student_absence_model.dart';
import 'package:samy_mossad_assistant/modules/students/domain/entities/student_report_entity.dart';

int _toInt(dynamic value) => int.tryParse('$value') ?? 0;

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<Map<String, dynamic>> _asMapList(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];

class OnlineExamResultModel extends OnlineExamResultEntity {
  const OnlineExamResultModel({
    required super.resultId,
    required super.examId,
    required super.examName,
    required super.lessonName,
    required super.isCorrected,
    required super.questionsCount,
    super.score,
    super.takenAt,
    super.correctedAt,
  });

  factory OnlineExamResultModel.fromJson(Map<String, dynamic> json) {
    return OnlineExamResultModel(
      resultId: _toInt(json['result_id']),
      examId: _toInt(json['exam_id']),
      examName: json['exam_name']?.toString() ?? '',
      lessonName: json['lesson_name']?.toString() ?? '',
      isCorrected: json['is_corrected'] == true || json['is_corrected'] == 1,
      questionsCount: _toInt(json['questions_count']),
      score: num.tryParse('${json['score']}'),
      takenAt: json['taken_at']?.toString(),
      correctedAt: json['corrected_at']?.toString(),
    );
  }
}

class StudentReportModel extends StudentReportEntity {
  const StudentReportModel({
    required super.attendanceSummary,
    required super.lectures,
    required super.onlineExamsSummary,
    required super.onlineExams,
  });

  factory StudentReportModel.fromJson(Map<String, dynamic> data) {
    final attendance = _asMap(data['attendance']);
    final attendanceSummary = _asMap(attendance['summary']);
    final onlineExams = _asMap(data['online_exams']);
    final onlineSummary = _asMap(onlineExams['summary']);

    return StudentReportModel(
      attendanceSummary: AttendanceSummaryEntity(
        total: _toInt(attendanceSummary['total']),
        attended: _toInt(attendanceSummary['attended']),
        notAttended: _toInt(attendanceSummary['not_attended']),
        makeUp: _toInt(attendanceSummary['make_up']),
      ),
      lectures: _asMapList(
        attendance['lectures'],
      ).map(AbsenceLectureModel.fromJson).toList(),
      onlineExamsSummary: OnlineExamsSummaryEntity(
        total: _toInt(onlineSummary['total']),
        corrected: _toInt(onlineSummary['corrected']),
        notCorrected: _toInt(onlineSummary['not_corrected']),
      ),
      onlineExams: _asMapList(
        onlineExams['results'],
      ).map(OnlineExamResultModel.fromJson).toList(),
    );
  }
}
