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
        backgroundColor: AppConstants.scaffoldBgColor,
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
                SizedBox(height: 22.h),
                BlocBuilder<AnalysisCubit, AnalysisState>(
                  buildWhen: (previous, current) =>
                      current is AnalysisInitial ||
                      current is AnalysisHistoryLoading ||
                      current is AnalysisHistoryLoaded ||
                      current is AnalysisHistoryError,
                  builder: (context, state) {
                    final isLoading =
                        state is AnalysisHistoryLoading || state is AnalysisInitial;
                    final analyses = state is AnalysisHistoryLoaded
                        ? state.analyses
                        : const <ResumeAnalysisModel>[];
                    final latest =
                        state is AnalysisHistoryLoaded ? state.latestCompleted : null;
                    final errorMessage =
                        state is AnalysisHistoryError ? state.message : null;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroCard(latest: latest, isLoading: isLoading),
                        SizedBox(height: 24.h),
                        _quickActions(),
                        SizedBox(height: 28.h),
                        _recentActivityHeader(),
                        SizedBox(height: 12.h),
                        if (errorMessage != null)
                          _errorCard(errorMessage)
                        else if (isLoading)
                          _historyPlaceholder()
                        else if (analyses.isEmpty)
                          _emptyHistory()
                        else
                          ...analyses.take(4).map(_historyTile),
                      ],
                    );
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

  Widget _heroCard({required ResumeAnalysisModel? latest, required bool isLoading}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 22.h),
      decoration: BoxDecoration(
        gradient: AppConstants.brandGradient,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryColor.withValues(alpha: .28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              final name = state is Authenticated
                  ? state.user.fullname.split(' ').first
                  : 'there';
              return Text(
                'Hi $name',
                style: TextStyle(
                  fontSize: 21.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              );
            },
          ),
          SizedBox(height: 4.h),
          Text(
            "Let's boost your career today",
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white.withValues(alpha: .82),
            ),
          ),
          SizedBox(height: 20.h),
          Container(height: 1, color: Colors.white.withValues(alpha: .18)),
          SizedBox(height: 18.h),
          if (isLoading)
            _heroLoadingRow()
          else if (latest != null)
            _heroScoreRow(latest)
          else
            _heroEmptyRow(),
        ],
      ),
    );
  }

  Widget _heroScoreRow(ResumeAnalysisModel analysis) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AtsScoreDetailScreen(analysisId: analysis.id),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56.w,
            height: 56.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: analysis.overallPercentage / 100,
                  strokeWidth: 5.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: .2),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
                Text(
                  '${analysis.overallPercentage}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Latest Resume Score',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withValues(alpha: .8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  analysis.fileName ?? 'Your Resume',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Grade ${analysis.overallGrade}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 2.w),
                const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroEmptyRow() {
    return GestureDetector(
      onTap: () => widget.onNavigateToTab(1),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: const Icon(Icons.cloud_upload_outlined, color: Colors.white, size: 20),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analyze your first resume',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Get an ATS score in seconds',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: Colors.white.withValues(alpha: .8),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
        ],
      ),
    );
  }

  Widget _heroLoadingRow() {
    return Row(
      children: [
        SizedBox(
          width: 18.w,
          height: 18.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: const AlwaysStoppedAnimation(Colors.white),
            backgroundColor: Colors.white.withValues(alpha: .2),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          'Loading your resume score…',
          style: TextStyle(fontSize: 12.5.sp, color: Colors.white.withValues(alpha: .85)),
        ),
      ],
    );
  }

  Widget _quickActions() {
    final actions = [
      {
        'icon': Icons.cloud_upload_outlined,
        'label': 'Upload',
        'tab': 1,
        'color': AppConstants.primaryColor,
      },
      {
        'icon': Icons.work_outline_rounded,
        'label': 'Jobs',
        'tab': 2,
        'color': AppConstants.tealAccentColor,
      },
      {
        'icon': Icons.person_outline_rounded,
        'label': 'Profile',
        'tab': 3,
        'color': AppConstants.warningColor,
      },
    ];

    return Row(
      children: actions.map((action) {
        final isLast = action == actions.last;
        final color = action['color'] as Color;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 12.w),
            child: GestureDetector(
              onTap: () => widget.onNavigateToTab(action['tab'] as int),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: AppConstants.softShadow(),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(11.sp),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(action['icon'] as IconData, color: color, size: 21.sp),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      action['label'] as String,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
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
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: AppConstants.softShadow(),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppConstants.textSecondaryColor.withValues(alpha: .1),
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
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _historyPlaceholder() {
    return Container(
      height: 96.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: AppConstants.softShadow(),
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
        boxShadow: AppConstants.softShadow(),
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
        boxShadow: AppConstants.softShadow(),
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
