import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:samy_mossad_assistant/core/injection_container.dart' as di;
import 'package:samy_mossad_assistant/modules/center_exams/domain/entities/center_exam_entity.dart';
import 'package:samy_mossad_assistant/modules/center_exams/domain/entities/exam_result_entity.dart';
import 'package:samy_mossad_assistant/modules/center_exams/presentation/add_exam_results_screen.dart';
import 'package:samy_mossad_assistant/modules/center_exams/presentation/cubit/exam_results_cubit.dart';
import 'package:samy_mossad_assistant/modules/center_exams/presentation/cubit/exam_results_state.dart';
import 'package:url_launcher/url_launcher.dart';

class ExamResultsScreen extends StatelessWidget {
  final CenterExamEntity exam;

  const ExamResultsScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ExamResultsCubit(di.sl(), di.sl(), di.sl(), di.sl(), di.sl(), exam.id)
            ..loadExamResults(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(exam.name),
          centerTitle: true,
          actions: [
            BlocBuilder<ExamResultsCubit, ExamResultsState>(
              builder: (context, state) {
                if (state is ExamResultsLoaded) {
                  return PopupMenuButton<SortType>(
                    icon: const Icon(Icons.sort),
                    tooltip: 'ترتيب',
                    onSelected: (sortType) {
                      context.read<ExamResultsCubit>().sortResults(sortType);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: SortType.highToLow,
                        child: Row(
                          children: [
                            Icon(
                              Icons.arrow_downward,
                              size: 20,
                              color: state.sortType == SortType.highToLow
                                  ? Colors.orange
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            const Text('من الأعلى للأقل'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: SortType.lowToHigh,
                        child: Row(
                          children: [
                            Icon(
                              Icons.arrow_upward,
                              size: 20,
                              color: state.sortType == SortType.lowToHigh
                                  ? Colors.orange
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            const Text('من الأقل للأعلى'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: SortType.alphabetical,
                        child: Row(
                          children: [
                            Icon(
                              Icons.sort_by_alpha,
                              size: 20,
                              color: state.sortType == SortType.alphabetical
                                  ? Colors.orange
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            const Text('ترتيب أبجدي'),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  context.read<ExamResultsCubit>().loadExamResults();
                },
                icon: const Icon(Icons.refresh),
                tooltip: 'تحديث',
              ),
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () async {
              final cubit = context.read<ExamResultsCubit>();
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddExamResultsScreen(exam: exam, cubit: cubit),
                ),
              );
              // Refresh results when returning from add screen
              if (context.mounted) {
                cubit.loadExamResults();
              }
            },
            child: const Icon(Icons.add),
          ),
        ),
        body: BlocListener<ExamResultsCubit, ExamResultsState>(
          listener: (context, state) {
            if (state is ExamResultsAddError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<ExamResultsCubit, ExamResultsState>(
            builder: (context, state) {
              if (state is ExamResultsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ExamResultsError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<ExamResultsCubit>().loadExamResults();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }

              if (state is ExamResultsLoaded) {
                return Column(
                  children: [
                    // Exam Info Card
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn(
                            'الدرجة الكلية',
                            exam.totalMarks.toString(),
                            Colors.orange,
                          ),
                          _buildStatColumn(
                            'عدد الطلاب',
                            state.allResults.length.toString(),
                            Colors.blue,
                          ),
                          _buildStatColumn(
                            'المتوسط',
                            state.allResults.isEmpty
                                ? '0'
                                : (state.allResults
                                              .map((r) => r.mark)
                                              .reduce((a, b) => a + b) /
                                          state.allResults.length)
                                      .toStringAsFixed(1),
                            Colors.green,
                          ),
                        ],
                      ),
                    ),

                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'ابحث بالاسم أو الكود أو الهاتف',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (value) {
                          context.read<ExamResultsCubit>().searchResults(value);
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Results List
                    Expanded(
                      child: state.filteredResults.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_off_outlined,
                                    size: 80,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'لا توجد نتائج',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: state.filteredResults.length,
                              itemBuilder: (context, index) {
                                final result = state.filteredResults[index];
                                final percentage =
                                    (result.mark / exam.totalMarks * 100);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      _showResultDetails(
                                        context,
                                        result,
                                        exam.totalMarks,
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          // Rank Badge
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: _getRankColor(percentage),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${index + 1}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),

                                          // Student Info
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  result.studentName,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'كود: ${result.studentCode}',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Mark
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${result.mark.toStringAsFixed(1)}',
                                                style: TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.bold,
                                                  color: _getRankColor(
                                                    percentage,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                'من ${exam.totalMarks}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                            ),
                                            tooltip: 'تعديل الدرجة',
                                            onPressed: () =>
                                                _showEditResultDialog(
                                                  context,
                                                  result,
                                                  exam.totalMarks,
                                                ),
                                          ),
                                          PopupMenuButton<bool>(
                                            icon: const Icon(
                                              Icons.chat,
                                              color: _whatsappGreen,
                                            ),
                                            tooltip: 'إرسال الدرجة واتساب',
                                            onSelected: (toParent) =>
                                                _sendWhatsAppResult(
                                                  context,
                                                  exam,
                                                  result,
                                                  toParent: toParent,
                                                ),
                                            itemBuilder: (context) => [
                                              const PopupMenuItem(
                                                value: false,
                                                child: Text('إرسال للطالب'),
                                              ),
                                              const PopupMenuItem(
                                                value: true,
                                                child: Text('إرسال لولي الأمر'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getRankColor(double percentage) {
    if (percentage >= 85) return Colors.green;
    if (percentage >= 65) return Colors.blue;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }

  Future<void> _showEditResultDialog(
    BuildContext context,
    ExamResultEntity result,
    num totalMarks,
  ) async {
    final cubit = context.read<ExamResultsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _EditResultDialog(
        result: result,
        totalMarks: totalMarks,
        cubit: cubit,
      ),
    );

    if (saved == true) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('تم تعديل الدرجة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
      await cubit.loadExamResults();
    }
  }

  Future<void> _confirmDeleteResult(
    BuildContext context,
    ExamResultEntity result,
  ) async {
    final cubit = context.read<ExamResultsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الدرجة'),
        content: Text('هل أنت متأكد من حذف درجة ${result.studentName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final error = await cubit.deleteResult(studentCode: result.studentCode);
    messenger.showSnackBar(
      SnackBar(
        content: Text(error ?? 'تم حذف الدرجة بنجاح'),
        backgroundColor: error == null ? Colors.green : Colors.red,
      ),
    );
    if (error == null) await cubit.loadExamResults();
  }

  void _showResultDetails(
    BuildContext screenContext,
    ExamResultEntity result,
    int totalMarks,
  ) {
    final percentage = (result.mark / totalMarks * 100);

    showModalBottomSheet(
      context: screenContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getRankColor(percentage),
                  radius: 30,
                  child: Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.studentName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'كود: ${result.studentCode}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildDetailRow(
              Icons.grade,
              'الدرجة',
              '${result.mark.toStringAsFixed(1)} من $totalMarks',
            ),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.phone, 'رقم الطالب', result.studentPhone),
            const SizedBox(height: 12),
            _buildDetailRow(
              Icons.phone_android,
              'رقم ولي الأمر',
              result.parentPhone,
            ),
            if (result.notes != null && result.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildDetailRow(Icons.note, 'ملاحظات', result.notes!),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditResultDialog(screenContext, result, totalMarks);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('تعديل الدرجة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmDeleteResult(screenContext, result);
                    },
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('حذف الدرجة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _makePhoneCall(context, result.studentPhone),
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('اتصال بالطالب'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _makePhoneCall(context, result.parentPhone),
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('اتصال بولي الأمر'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _sendWhatsAppResult(
                      context,
                      exam,
                      result,
                      toParent: false,
                    ),
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('إرسال الدرجة للطالب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _whatsappGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _sendWhatsAppResult(
                      context,
                      exam,
                      result,
                      toParent: true,
                    ),
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('إرسال الدرجة لولي الأمر'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _whatsappGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.orange, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _makePhoneCall(BuildContext context, String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يمكن فتح تطبيق الهاتف')),
        );
      }
    }
  }
}

const _whatsappGreen = Color(0xFF25D366);

String _normalizePhoneForWhatsApp(String phone) {
  var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('0')) {
    digits = '20${digits.substring(1)}';
  } else if (!digits.startsWith('20')) {
    digits = '20$digits';
  }
  return digits;
}

String _buildResultMessage(
  CenterExamEntity exam,
  ExamResultEntity result, {
  required bool toParent,
}) {
  final percentage = (result.mark / exam.totalMarks * 100).toStringAsFixed(0);
  final notesLine = (result.notes != null && result.notes!.isNotEmpty)
      ? '\nملاحظات: ${result.notes}'
      : '';
  if (toParent) {
    return 'السلام عليكم، ولي أمر الطالب/ة ${result.studentName}\n'
        'نفيدكم بأن درجة الطالب/ة ${result.studentName} في اختبار '
        '"${exam.name}" هي ${result.mark.toStringAsFixed(1)} '
        'من ${exam.totalMarks} ($percentage%).$notesLine';
  }
  return 'السلام عليكم ${result.studentName}\n'
      'نفيدك بأن درجتك في اختبار "${exam.name}" هي '
      '${result.mark.toStringAsFixed(1)} من ${exam.totalMarks} '
      '($percentage%).$notesLine';
}

Future<void> _sendWhatsAppResult(
  BuildContext context,
  CenterExamEntity exam,
  ExamResultEntity result, {
  required bool toParent,
}) async {
  final phone = toParent ? result.parentPhone : result.studentPhone;
  final message = _buildResultMessage(exam, result, toParent: toParent);
  final uri = Uri.parse(
    'https://wa.me/${_normalizePhoneForWhatsApp(phone)}'
    '?text=${Uri.encodeComponent(message)}',
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا يمكن فتح تطبيق واتساب')));
    }
  }
}

class _EditResultDialog extends StatefulWidget {
  final ExamResultEntity result;
  final num totalMarks;
  final ExamResultsCubit cubit;

  const _EditResultDialog({
    required this.result,
    required this.totalMarks,
    required this.cubit,
  });

  @override
  State<_EditResultDialog> createState() => _EditResultDialogState();
}

class _EditResultDialogState extends State<_EditResultDialog> {
  late final TextEditingController _markController;
  late final TextEditingController _notesController;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final mark = widget.result.mark;
    _markController = TextEditingController(
      text: mark % 1 == 0 ? mark.toInt().toString() : mark.toString(),
    );
    _notesController = TextEditingController(text: widget.result.notes ?? '');
  }

  @override
  void dispose() {
    _markController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final notes = _notesController.text.trim();
    final ok = await widget.cubit.updateResult(
      studentId: widget.result.studentCode,
      mark: double.parse(_markController.text),
      notes: notes.isEmpty ? null : notes,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل في تعديل الدرجة'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('تعديل درجة ${widget.result.studentName}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _markController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'الدرجة *',
                hintText: 'من ${widget.totalMarks}',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final mark = double.tryParse(value ?? '');
                if (mark == null) return 'من فضلك أدخل رقم صحيح';
                if (mark < 0 || mark > widget.totalMarks) {
                  return 'الدرجة يجب أن تكون بين 0 و ${widget.totalMarks}';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'جاري الحفظ...' : 'حفظ'),
        ),
      ],
    );
  }
}
