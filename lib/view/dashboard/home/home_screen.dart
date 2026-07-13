import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/analysis/analysis_cubit.dart';
import 'package:hirenix/cubit/analysis/analysis_state.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/upload/ats_score_detail_screen.dart';
import 'package:hirenix/view/widget/custom_text.dart';
import 'package:hirenix/view/widget/custom_top_bar.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int index) onNavigateToTab;

  const HomeScreen({super.key, required this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AnalysisCubit>().loadHistory();
  }

  Future<void> _onRefresh() async {
    await context.read<AnalysisCubit>().loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppConstants.primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomTopBar(),
                SizedBox(height: 26.h),
                _greeting(),
                SizedBox(height: 22.h),
                BlocBuilder<AnalysisCubit, AnalysisState>(
                  buildWhen: (previous, current) =>
                      current is AnalysisInitial ||
                      current is AnalysisHistoryLoading ||
                      current is AnalysisHistoryLoaded ||
                      current is AnalysisHistoryError,
                  builder: (context, state) {
                    if (state is AnalysisHistoryError) {
                      return _errorCard(state.message);
                    }

                    if (state is AnalysisHistoryLoaded) {
                      final latest = state.latestCompleted;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          latest != null
                              ? _scoreCard(latest)
                              : _uploadCtaCard(),
                          SizedBox(height: 26.h),
                          _quickActions(),
                          SizedBox(height: 26.h),
                          _recentActivityHeader(),
                          SizedBox(height: 12.h),
                          if (state.analyses.isEmpty)
                            _emptyHistory()
                          else
                            ...state.analyses
                                .take(4)
                                .map((a) => _historyTile(a)),
                        ],
                      );
                    }

                    // Loading / Initial
                    return _loadingScoreCard();
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _greeting() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final name = state is Authenticated
            ? state.user.fullname.split(' ').first
            : 'there';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: 'Hi $name,',
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppConstants.appBlackColor,
            ),
            SizedBox(height: 6.h),
            CustomText(
              text: "Let's boost your career today.",
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ],
        );
      },
    );
  }

  Widget _scoreCard(ResumeAnalysisModel analysis) {
    final color = _gradeColor(analysis.overallPercentage);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AtsScoreDetailScreen(analysisId: analysis.id),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(18.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppConstants.borderColor),
          boxShadow: [
            BoxShadow(
              color: AppConstants.appBlackColor.withValues(alpha: .04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 72.w,
              height: 72.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: analysis.overallPercentage / 100,
                    strokeWidth: 7.w,
                    backgroundColor: AppConstants.scaffoldBgColor,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                  Text(
                    '${analysis.overallPercentage}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.appBlackColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Latest Resume Score',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppConstants.textSecondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    analysis.fileName ?? 'Your Resume',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.appBlackColor,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      'Grade ${analysis.overallGrade}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppConstants.textSecondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadCtaCard() {
    return GestureDetector(
      onTap: () => widget.onNavigateToTab(1),
      child: Container(
        padding: EdgeInsets.all(20.sp),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.sp),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                color: Colors.white,
                size: 26.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analyze your first resume',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Get an ATS score and tailored job matches',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: .9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _quickActions() {
    final actions = [
      {
        'icon': Icons.cloud_upload_outlined,
        'label': 'Upload\nResume',
        'tab': 1,
      },
      {'icon': Icons.work_outline_rounded, 'label': 'Job\nMatches', 'tab': 2},
      {'icon': Icons.person_outline_rounded, 'label': 'My\nProfile', 'tab': 3},
    ];

    return Row(
      children: actions.map((action) {
        final isLast = action == actions.last;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 12.w),
            child: GestureDetector(
              onTap: () => widget.onNavigateToTab(action['tab'] as int),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppConstants.borderColor),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.sp),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withValues(
                          alpha: .1,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        action['icon'] as IconData,
                        color: AppConstants.primaryColor,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      action['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _recentActivityHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppConstants.appBlackColor,
          ),
        ),
        GestureDetector(
          onTap: () => widget.onNavigateToTab(3),
          child: Text(
            'See all',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _historyTile(ResumeAnalysisModel analysis) {
    final statusColor = analysis.isCompleted
        ? _gradeColor(analysis.overallPercentage)
        : analysis.isFailed
        ? AppConstants.appRedColor
        : AppConstants.secondaryColor;

    final statusLabel = analysis.isCompleted
        ? '${analysis.overallPercentage}% • ${analysis.overallGrade}'
        : analysis.isFailed
        ? 'Analysis failed'
        : 'Analyzing...';

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: GestureDetector(
        onTap: () {
          if (analysis.isCompleted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AtsScoreDetailScreen(analysisId: analysis.id),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(statusLabel)),
            );
          }
        },
        child: Container(
          padding: EdgeInsets.all(12.sp),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppConstants.borderColor),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppConstants.textSecondaryColor.withValues(
                    alpha: .1,
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: AppConstants.primaryColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysis.fileName ?? 'Resume',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.appBlackColor,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      statusLabel,
                      style: TextStyle(fontSize: 12.sp, color: statusColor, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppConstants.textSecondaryColor,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingScoreCard() {
    return Container(
      height: 108.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppConstants.borderColor),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppConstants.primaryColor),
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppConstants.borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: AppConstants.textSecondaryColor,
            size: 28.sp,
          ),
          SizedBox(height: 10.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 10.h),
          TextButton(
            onPressed: () => context.read<AnalysisCubit>().loadHistory(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _emptyHistory() {
    return Container(
      padding: EdgeInsets.all(20.sp),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppConstants.borderColor),
      ),
      child: Text(
        'No resumes analyzed yet',
        style: TextStyle(
          fontSize: 13.sp,
          color: AppConstants.textSecondaryColor,
        ),
      ),
    );
  }

  Color _gradeColor(int percentage) {
    if (percentage >= 80) return AppConstants.successColor;
    if (percentage >= 50) return AppConstants.primaryColor;
    return AppConstants.appRedColor;
  }
}
