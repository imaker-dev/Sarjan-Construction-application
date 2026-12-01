import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/constants/safety_induction_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/data/repositories/induction_repository_impl.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/domain/models/induction_models.dart';

class InductionAssessmentScreen extends StatefulWidget {
  final InductionRecord record;

  const InductionAssessmentScreen({
    super.key,
    required this.record,
  });

  @override
  State<InductionAssessmentScreen> createState() => _InductionAssessmentScreenState();
}

class _InductionAssessmentScreenState extends State<InductionAssessmentScreen> {
  final _repository = InductionRepositoryImpl();

  final List<AssessmentQuestion> _questions = const [
    AssessmentQuestion(
      id: 'Q1',
      questionText: 'What is the mandatory minimum PPE required before entering any active construction site?',
      options: [
        'Safety Helmet, High-Vis Vest and Safety Shoes',
        'Only Safety Shoes',
        'Sunglasses and Casual Cap',
        'No PPE required if in walkways',
      ],
      correctOptionIndex: 0,
    ),
    AssessmentQuestion(
      id: 'Q2',
      questionText: 'When working at heights above 1.8 meters, what equipment is mandatory?',
      options: [
        'Holding onto rebar firmly',
        'Full Body Harness 100% tied off to certified anchor point',
        'Ordinary safety belt without lanyard',
        'Standing on empty paint drums',
      ],
      correctOptionIndex: 1,
    ),
    AssessmentQuestion(
      id: 'Q3',
      questionText: 'What should you do immediately if you discover an exposed electrical wire?',
      options: [
        'Touch it with bare hands to test current',
        'Cover it with newspaper',
        'Stop work, cordon off the area and notify the Safety Officer / Electrical Engineer',
        'Ignore and continue with own work',
      ],
      correctOptionIndex: 2,
    ),
  ];

  final Map<int, int> _selectedAnswers = {};
  bool _isSubmitted = false;
  int _score = 0;
  AssessmentResult? _result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyInductionStrings.safetyAssessmentQuiz),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        SafetyInductionStrings.safety018KnowledgeAssessment,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(SafetyInductionStrings.passMark70, style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Candidate: ${widget.record.labourName} (${widget.record.trade})', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Labour ID: ${widget.record.labourId} â€¢ Attempt: #1', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (_isSubmitted) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _result == AssessmentResult.passed
                    ? AppPalette.success.withValues(alpha: 0.15)
                    : AppPalette.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _result == AssessmentResult.passed ? AppPalette.success : AppPalette.error,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _result == AssessmentResult.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: _result == AssessmentResult.passed ? AppPalette.success : AppPalette.error,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result == AssessmentResult.passed
                        ? SafetyInductionStrings.assessmentPassed
                        : SafetyInductionStrings.assessmentFailed,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _result == AssessmentResult.passed ? AppPalette.success : AppPalette.error,
                    ),
                  ),
                  Text('Final Score: $_score%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    _result == AssessmentResult.passed
                        ? SafetyInductionStrings.inductionRecordCertifiedWorkerIsAuthorized
                        : SafetyInductionStrings.workerMustUndergoReTrainingBeforeRetakingT,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          ...List.generate(_questions.length, (qIdx) {
            final q = _questions[qIdx];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${qIdx + 1} of ${_questions.length}',
                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(q.questionText, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 12),
                    ...List.generate(q.options.length, (optIdx) {
                      return RadioListTile<int>(
                        value: optIdx,

                        groupValue: _selectedAnswers[qIdx],
                        dense: true,
                        title: Text(q.options[optIdx], style: const TextStyle(fontSize: 13)),

                        onChanged: _isSubmitted
                            ? null
                            : (val) {
                                setState(() {
                                  _selectedAnswers[qIdx] = val!;
                                });
                              },
                      );
                    }),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          if (!_isSubmitted)
            AppButton(
              text: SafetyInductionStrings.submitAssessmentAnswers,
              icon: Icons.send_rounded,
              onPressed: _selectedAnswers.length < _questions.length
                  ? null
                  : () async {
                      int correctCount = 0;
                      for (int i = 0; i < _questions.length; i++) {
                        if (_selectedAnswers[i] == _questions[i].correctOptionIndex) {
                          correctCount++;
                        }
                      }
                      final calcScore = ((correctCount / _questions.length) * 100).round();
                      final result = calcScore >= 70 ? AssessmentResult.passed : AssessmentResult.failed;

                      final assessment = InductionAssessment(
                        id: 'ASM-${DateTime.now().millisecondsSinceEpoch}',
                        labourId: widget.record.labourId,
                        labourName: widget.record.labourName,
                        sessionId: 'SES-01',
                        questions: _questions,
                        selectedAnswers: _selectedAnswers,
                        score: calcScore,
                        passMark: 70,
                        result: result,
                        attemptNumber: 1,
                        assessedAt: DateTime.now(),
                      );

                      await _repository.submitAssessment(assessment);

                      setState(() {
                        _isSubmitted = true;
                        _score = calcScore;
                        _result = result;
                      });
                    },
            )
          else
            AppButton(
              text: SafetyInductionStrings.doneReturnToInductionRegister,
              icon: Icons.arrow_back_rounded,
              isOutlined: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );
  }
}
