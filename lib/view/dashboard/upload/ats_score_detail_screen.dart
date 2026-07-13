import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/analysis/analysis_cubit.dart';
import 'package:hirenix/cubit/analysis/analysis_state.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/jobs/jobs_screen.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_text.dart';
import 'package:hirenix/view/widget/custom_top_bar.dart';

class AtsScoreDetailScreen extends StatefulWidget {
  final String analysisId;

  const AtsScoreDetailScreen({super.key, required this.analysisId});

  @override
  State<AtsScoreDetailScreen> createState() => _AtsScoreDetailScreenState();
}

class _AtsScoreDetailScreenState extends State<AtsScoreDetailScreen> {
  bool _showSuggestions = false;

  static const _sectionOrder = [
    'summary',
    'skills',
    'experience',
    'education',
    'projects',
    'keywords',
    'formatting',
  ];

  static const _sectionLabels = {
    'summary': 'SUMMARY',
    'skills': 'SKILLS',
    'experience': 'EXPERIENCE',
    'education': 'EDUCATION',
    'projects': 'PROJECTS',
    'keywords': 'KEYWORDS',
    'formatting': 'FORMATTING',
  };

  @override
  void initState() {
    super.initState();
    context.read<AnalysisCubit>().loadAnalysisDetail(widget.analysisId);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocBuilder<AnalysisCubit, AnalysisState>(
          buildWhen: (previous, current) =>
              current is AnalysisDetailLoading ||
              current is AnalysisDetailLoaded ||
              current is AnalysisDetailError,
          builder: (context, state) {
            if (state is AnalysisDetailError) {
              return _errorView(state.message);
            }

            if (state is AnalysisDetailLoaded) {
              return _content(state.analysis);
            }

            return const Center(
              child: CircularProgressIndicator(color: AppConstants.primaryColor),
            );
          },
        ),
      ),
    );
  }

  Widget _errorView(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          const CustomTopBar(),
          const Spacer(),
          Icon(Icons.wifi_off_rounded, color: AppConstants.textSecondaryColor, size: 40.sp),
          SizedBox(height: 16.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppConstants.textSecondaryColor),
          ),
          SizedBox(height: 16.h),
          TextButton(
            onPressed: () => context.read<AnalysisCubit>().loadAnalysisDetail(widget.analysisId),
            child: const Text('Retry'),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _content(ResumeAnalysisModel analysis) {
    if (analysis.isProcessing) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          children: [
            const CustomTopBar(),
            const Spacer(),
            const CircularProgressIndicator(color: AppConstants.secondaryColor),
            SizedBox(height: 16.h),
            Text(
              'Still analyzing your resume...',
              style: TextStyle(fontSize: 14.sp, color: AppConstants.textSecondaryColor),
            ),
            const Spacer(),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          const CustomTopBar(),
          SizedBox(height: 20.h),
          _scoreSection(analysis),
          SizedBox(height: 45.h),
          _scoreBreakdownSection(analysis),
          SizedBox(height: 24.h),
          if (analysis.suggestions.isNotEmpty) _suggestionsSection(analysis),
          SizedBox(height: 24.h),
          _bottomActionSection(),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _scoreSection(ResumeAnalysisModel analysis) {
    final color = _gradeColor(analysis.overallPercentage);
    return SizedBox(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160.w,
                height: 160.w,
                child: CircularProgressIndicator(
                  value: analysis.overallPercentage / 100,
                  strokeWidth: 10.w,
                  backgroundColor: AppConstants.scaffoldBgColor,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "${analysis.overallPercentage}",
                          style: TextStyle(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.appBlackColor,
                          ),
                        ),
                        TextSpan(
                          text: "/100",
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w500,
                            color: AppConstants.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: CustomText(
                      text: _scoreLabel(analysis.overallPercentage),
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 40.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                CustomText(
                  text: _scoreTitle(analysis.overallPercentage),
                  fontSize: 25.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.appBlackColor,
                ),
                SizedBox(height: 12.h),
                CustomText(
                  text: analysis.detectedRole.isNotEmpty
                      ? "Detected role: ${analysis.detectedRole}"
                      : "Your resume has been analyzed across all key ATS sections.",
                  fontSize: 16.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreBreakdownSection(ResumeAnalysisModel analysis) {
    final scores = _sectionOrder
        .where((key) => analysis.sectionScores.containsKey(key))
        .map((key) => MapEntry(key, analysis.sectionScores[key]!))
        .toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Score Breakdown",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.indigo.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bar_chart,
                  size: 18,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ...scores.map((entry) {
            final section = entry.value;
            final color = _gradeColor(section.percentage);
            return Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _sectionLabels[entry.key] ?? entry.key.toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      Text(
                        "${section.percentage}%",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: section.percentage / 100,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE8EEF7),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _suggestionsSection(ResumeAnalysisModel analysis) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _showSuggestions = !_showSuggestions),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Suggestions (${analysis.suggestions.length})",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.appBlackColor,
                  ),
                ),
                Icon(
                  _showSuggestions ? Icons.expand_less : Icons.expand_more,
                  color: AppConstants.textSecondaryColor,
                ),
              ],
            ),
          ),
          if (_showSuggestions) ...[
            SizedBox(height: 16.h),
            ...analysis.suggestions.map(
              (s) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 5.h),
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        color: _severityColor(s.severity),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.message,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppConstants.appBlackColor,
                              height: 1.4,
                            ),
                          ),
                          if ((s.fix ?? '').isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              s.fix!,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontStyle: FontStyle.italic,
                                color: AppConstants.textSecondaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bottomActionSection() {
    return Column(
      children: [
        CustomButton(
          text: "VIEW JOB MATCHES",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => JobsScreen(onNavigateToTab: (_) {}),
            ),
          ),
          width: double.infinity,
          icon: Icons.work_outline_rounded,
        ),

        SizedBox(height: 16.h),

        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Center(
            child: Text(
              "POWERED BY HIRENIX AI ENGINE",
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _scoreLabel(int percentage) {
    if (percentage >= 85) return "VERY STRONG";
    if (percentage >= 70) return "STRONG";
    if (percentage >= 50) return "NEEDS WORK";
    return "WEAK";
  }

  String _scoreTitle(int percentage) {
    if (percentage >= 85) return "Looking Good!";
    if (percentage >= 70) return "Almost There!";
    if (percentage >= 50) return "Room To Improve";
    return "Needs Attention";
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return AppConstants.appRedColor;
      case 'high':
        return const Color(0xFFF59E0B);
      case 'medium':
        return AppConstants.primaryColor;
      default:
        return AppConstants.textSecondaryColor;
    }
  }

  Color _gradeColor(int percentage) {
    if (percentage >= 80) return AppConstants.successColor;
    if (percentage >= 50) return const Color(0xFF4F46E5);
    return AppConstants.appRedColor;
  }
}
