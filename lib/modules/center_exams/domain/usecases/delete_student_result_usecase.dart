import 'package:dartz/dartz.dart';
import 'package:samy_mossad_assistant/modules/center_exams/domain/repository/exam_results_repository.dart';

class DeleteStudentResultUseCase {
  final ExamResultsRepository repository;

  DeleteStudentResultUseCase({required this.repository});

  Future<Either<String, void>> call({
    required int localExamId,
    required int studentId,
  }) async {
    return await repository.deleteStudentResult(
      localExamId: localExamId,
      studentId: studentId,
    );
  }
}
