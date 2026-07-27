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
    final c = AppTheme.of(context);
    return SafeArea(
      child: Scaffold(
        body: BlocBuilder<AnalysisCubit, AnalysisState>(
          buildWhen: (previous, current) =>
              current is AnalysisDetailLoading ||
              current is AnalysisDetailLoaded ||
              current is AnalysisDetailError,
          builder: (context, state) {
            if (state is AnalysisDetailError) {
              return _errorView(c, state.message);
            }

            if (state is AnalysisDetailLoaded) {
              return _content(c, state.analysis);
            }

            return Center(
              child: CircularProgressIndicator(color: c.primary),
            );
          },
        ),
      ),
    );
  }

  Widget _errorView(AppColors c, String message) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          const CustomTopBar(),
          const Spacer(),
          Icon(Icons.wifi_off_rounded, color: c.mutedForeground, size: 40.sp),
          SizedBox(height: 16.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: c.mutedForeground),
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

  Widget _content(AppColors c, ResumeAnalysisModel analysis) {
    if (analysis.isProcessing) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          children: [
            const CustomTopBar(),
            const Spacer(),
            CircularProgressIndicator(color: c.primary),
            SizedBox(height: 16.h),
            Text(
              'Still analyzing your resume...',
              style: TextStyle(fontSize: 14.sp, color: c.mutedForeground),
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
          _scoreSection(c, analysis),
          SizedBox(height: 24.h),
          _scoreBreakdownSection(c, analysis),
          SizedBox(height: 24.h),
          if (analysis.suggestions.isNotEmpty) _suggestionsSection(c, analysis),
          SizedBox(height: 24.h),
          _bottomActionSection(c),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _scoreSection(AppColors c, ResumeAnalysisModel analysis) {
    final color = AppConstants.gradeColor(analysis.overallPercentage);
    return Column(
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
                backgroundColor: c.background,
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
                          color: c.foreground,
                        ),
                      ),
                      TextSpan(
                        text: "/100",
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w500,
                          color: c.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8.r),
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
                color: c.foreground,
              ),
              SizedBox(height: 12.h),
              CustomText(
                text: analysis.detectedRole.isNotEmpty
                    ? "Detected role: ${analysis.detectedRole}"
                    : "Your resume has been analyzed across all key ATS sections.",
                fontSize: 16.sp,
                color: c.mutedForeground,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _scoreBreakdownSection(AppColors c, ResumeAnalysisModel analysis) {
    final scores = _sectionOrder
        .where((key) => analysis.sectionScores.containsKey(key))
        .map((key) => MapEntry(key, analysis.sectionScores[key]!))
        .toList();

    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Score Breakdown",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: c.foreground,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppConstants.warning.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.bar_chart,
                  size: 18.sp,
                  color: AppConstants.warning,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          ...scores.map((entry) {
            final section = entry.value;
            final color = AppConstants.gradeColor(section.percentage);
            return Padding(
              padding: EdgeInsets.only(bottom: 22.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _sectionLabels[entry.key] ?? entry.key.toUpperCase(),
                        style: TextStyle(
                          fontSize: 13.sp,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          color: c.mutedForeground,
                        ),
                      ),
                      Text(
                        "${section.percentage}%",
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ClipRect(
                    child: LinearProgressIndicator(
                      value: section.percentage / 100,
                      minHeight: 4.h,
                      backgroundColor: c.background,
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

  Widget _suggestionsSection(AppColors c, ResumeAnalysisModel analysis) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border),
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
                    color: c.foreground,
                  ),
                ),
                Icon(
                  _showSuggestions ? Icons.expand_less : Icons.expand_more,
                  color: c.mutedForeground,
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
                        color: AppConstants.severityColor(s.severity),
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
                              color: c.foreground,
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
                                color: c.mutedForeground,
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

  Widget _bottomActionSection(AppColors c) {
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
            color: c.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: Text(
              "POWERED BY HIRENIX AI ENGINE",
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: c.primary,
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

}
