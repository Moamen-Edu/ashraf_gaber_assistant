import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:samy_mossad_assistant/core/injection_container.dart' as di;
import 'package:samy_mossad_assistant/modules/lectures/presentation/student_absence_dialog.dart';
import 'package:samy_mossad_assistant/modules/students/domain/entities/student_entity.dart';
import 'package:samy_mossad_assistant/modules/students/domain/entities/student_report_entity.dart';
import 'package:samy_mossad_assistant/modules/students/presentation/cubit/student_report_cubit.dart';

/// تفاصيل الطالب: بيانات محلية دايماً، وتقرير كامل من السيرفر لو في إنترنت.
class StudentDetailsScreen extends StatelessWidget {
  final StudentEntity student;
  final bool isOnline;

  const StudentDetailsScreen({
    super.key,
    required this.student,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = di.sl<StudentReportCubit>();
        if (isOnline) cubit.load(student.studentId);
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(title: Text(student.name), centerTitle: true),
        body: BlocBuilder<StudentReportCubit, StudentReportState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _InfoCard(student: student),
                const SizedBox(height: 16),
                if (!isOnline)
                  const _Notice(
                    icon: Icons.wifi_off,
                    text: 'لا يوجد اتصال بالإنترنت، تظهر البيانات المحلية فقط',
                    color: Colors.orange,
                  )
                else if (state is StudentReportLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state is StudentReportError) ...[
                  _Notice(
                    icon: Icons.error_outline,
                    text: state.message,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.read<StudentReportCubit>().load(
                      student.studentId,
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ] else if (state is StudentReportLoaded)
                  ..._buildReport(state.report),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildReport(StudentReportEntity report) {
    final a = report.attendanceSummary;
    final o = report.onlineExamsSummary;

    return [
      const _SectionTitle('الحضور والغياب'),
      Row(
        children: [
          Expanded(child: _StatBox('الكل', a.total, Colors.blue)),
          const SizedBox(width: 8),
          Expanded(child: _StatBox('حضر', a.attended, Colors.green)),
          const SizedBox(width: 8),
          Expanded(child: _StatBox('غاب', a.notAttended, Colors.red)),
          const SizedBox(width: 8),
          Expanded(child: _StatBox('تعويض', a.makeUp, Colors.orange)),
        ],
      ),
      const SizedBox(height: 12),
      if (report.lectures.isEmpty)
        const _Notice(
          icon: Icons.event_busy,
          text: 'لا توجد محاضرات',
          color: Colors.grey,
        )
      else
        ...report.lectures.map((l) => AbsenceLectureTile(lecture: l)),
      const SizedBox(height: 16),
      const _SectionTitle('الاختبارات أونلاين'),
      Row(
        children: [
          Expanded(child: _StatBox('الكل', o.total, Colors.blue)),
          const SizedBox(width: 8),
          Expanded(child: _StatBox('تم التصحيح', o.corrected, Colors.green)),
          const SizedBox(width: 8),
          Expanded(child: _StatBox('لم يصحح', o.notCorrected, Colors.orange)),
        ],
      ),
      const SizedBox(height: 12),
      if (report.onlineExams.isEmpty)
        const _Notice(
          icon: Icons.assignment_outlined,
          text: 'لم يؤدِ أي اختبار أونلاين',
          color: Colors.grey,
        )
      else
        ...report.onlineExams.map((e) => _OnlineExamTile(exam: e)),
    ];
  }
}

class _InfoCard extends StatelessWidget {
  final StudentEntity student;

  const _InfoCard({required this.student});

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: Colors.grey[700])),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(Icons.badge, 'الكود', '${student.studentId}'),
            _row(Icons.phone, 'الهاتف', student.phone),
            _row(Icons.phone_android, 'ولي الأمر', student.parentPhone),
            _row(Icons.class_, 'الصف', student.classroom.name),
            _row(Icons.location_on, 'السنتر', student.center.name),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );
}

class _StatBox extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Notice({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

class _OnlineExamTile extends StatelessWidget {
  final OnlineExamResultEntity exam;

  const _OnlineExamTile({required this.exam});

  @override
  Widget build(BuildContext context) {
    final color = exam.isCorrected ? Colors.green : Colors.orange;
    final score = exam.score;
    final scoreText = exam.isCorrected && score != null
        ? 'الدرجة: ${score % 1 == 0 ? score.toInt() : score}'
        : 'لم يتم التصحيح بعد';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            exam.isCorrected
                ? Icons.assignment_turned_in
                : Icons.pending_actions,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.examName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (exam.lessonName.isNotEmpty)
                  Text(
                    exam.lessonName,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                Text(
                  '${exam.questionsCount} سؤال',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            scoreText,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
