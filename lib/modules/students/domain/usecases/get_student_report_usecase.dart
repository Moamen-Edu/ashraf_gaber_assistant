import 'package:dartz/dartz.dart';
import 'package:samy_mossad_assistant/modules/students/domain/entities/student_report_entity.dart';
import 'package:samy_mossad_assistant/modules/students/domain/repository/students_repository.dart';

class GetStudentReportUseCase {
  final StudentsRepository repository;

  GetStudentReportUseCase(this.repository);

  Future<Either<String, StudentReportEntity>> call(int studentCode) {
    return repository.getStudentFullReport(studentCode);
  }
}
