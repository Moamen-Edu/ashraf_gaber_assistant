import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:samy_mossad_assistant/modules/students/domain/entities/student_report_entity.dart';
import 'package:samy_mossad_assistant/modules/students/domain/usecases/get_student_report_usecase.dart';

abstract class StudentReportState {
  const StudentReportState();
}

class StudentReportLoading extends StudentReportState {
  const StudentReportLoading();
}

class StudentReportLoaded extends StudentReportState {
  final StudentReportEntity report;
  const StudentReportLoaded(this.report);
}

class StudentReportError extends StudentReportState {
  final String message;
  const StudentReportError(this.message);
}

class StudentReportCubit extends Cubit<StudentReportState> {
  final GetStudentReportUseCase getStudentReportUseCase;

  StudentReportCubit(this.getStudentReportUseCase)
    : super(const StudentReportLoading());

  Future<void> load(int studentCode) async {
    emit(const StudentReportLoading());
    final result = await getStudentReportUseCase(studentCode);
    if (isClosed) return;
    emit(
      result.fold(
        (error) => StudentReportError(error),
        (report) => StudentReportLoaded(report),
      ),
    );
  }
}
