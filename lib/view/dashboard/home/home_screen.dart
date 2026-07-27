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
    if (context.read<AuthCubit>().state is Authenticated) {
      context.read<AnalysisCubit>().loadHistory();
    }
  }

  Future<void> _onRefresh() async {
    if (context.read<AuthCubit>().state is Authenticated) {
      await context.read<AnalysisCubit>().loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: c.background,
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: c.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomTopBar(),
                SizedBox(height: 22.h),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, authState) {
                    if (authState is! Authenticated) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _guestHeroCard(c: c),
                          SizedBox(height: 24.h),
                          _quickActions(c: c),
                        ],
                      );
                    }

                    return BlocBuilder<AnalysisCubit, AnalysisState>(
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
                            _heroCard(latest: latest, isLoading: isLoading, c: c),
                            SizedBox(height: 24.h),
                            _quickActions(c: c),
                            SizedBox(height: 28.h),
                            _recentActivityHeader(c: c),
                            SizedBox(height: 12.h),
                            if (errorMessage != null)
                              _errorCard(errorMessage, c: c)
                            else if (isLoading)
                              _historyPlaceholder(c: c)
                            else if (analyses.isEmpty)
                              _emptyHistory(c: c)
                            else
                              ...analyses.take(4).map((a) => _historyTile(a, c: c)),
                          ],
                        );
                      },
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

  Widget _guestHeroCard({required AppColors c}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 22.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Hirenix',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: c.foreground,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Sign in to upload your resume, get an AI-powered ATS score, and discover jobs matched to you.',
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.5,
              color: c.mutedForeground,
            ),
          ),
          SizedBox(height: 18.h),
          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              ),
              child: const Text('Sign In / Sign Up'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard({required ResumeAnalysisModel? latest, required bool isLoading, required AppColors c}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 22.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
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
                  color: c.foreground,
                ),
              );
            },
          ),
          SizedBox(height: 4.h),
          Text(
            "Let's boost your career today",
            style: TextStyle(
              fontSize: 13.sp,
              color: c.mutedForeground,
            ),
          ),
          SizedBox(height: 20.h),
          Container(height: 1, color: c.border),
          SizedBox(height: 18.h),
          if (isLoading)
            _heroLoadingRow(c: c)
          else if (latest != null)
            _heroScoreRow(latest, c: c)
          else
            _heroEmptyRow(c: c),
        ],
      ),
    );
  }

  Widget _heroScoreRow(ResumeAnalysisModel analysis, {required AppColors c}) {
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
                  backgroundColor: c.muted,
                  valueColor: AlwaysStoppedAnimation(c.primary),
                ),
                Text(
                  '${analysis.overallPercentage}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: c.foreground,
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
                    color: c.mutedForeground,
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
                    color: c.foreground,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Grade ${analysis.overallGrade}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: c.primary,
                  ),
                ),
                SizedBox(width: 2.w),
                Icon(Icons.chevron_right_rounded, color: c.primary, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroEmptyRow({required AppColors c}) {
    return GestureDetector(
      onTap: () => widget.onNavigateToTab(1),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.cloud_upload_outlined, color: c.primary, size: 20),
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
                    color: c.foreground,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Get an ATS score in seconds',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: c.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: c.primary, size: 14),
        ],
      ),
    );
  }

  Widget _heroLoadingRow({required AppColors c}) {
    return Row(
      children: [
        SizedBox(
          width: 18.w,
          height: 18.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(c.primary),
            backgroundColor: c.muted,
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          'Loading your resume score…',
          style: TextStyle(fontSize: 12.5.sp, color: c.mutedForeground),
        ),
      ],
    );
  }

  Widget _quickActions({required AppColors c}) {
    final actions = [
      {
        'icon': Icons.cloud_upload_outlined,
        'label': 'Upload',
        'tab': 1,
      },
      {
        'icon': Icons.work_outline_rounded,
        'label': 'Jobs',
        'tab': 2,
      },
      {
        'icon': Icons.person_outline_rounded,
        'label': 'Profile',
        'tab': 3,
      },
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
                  color: c.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: c.border, width: 1),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(11.sp),
                      decoration: BoxDecoration(
                        color: c.primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(action['icon'] as IconData, color: c.primary, size: 21.sp),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      action['label'] as String,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: c.foreground,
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

  Widget _recentActivityHeader({required AppColors c}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Activity'.toUpperCase(),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: c.foreground,
            fontFamily: 'monospace',
          ),
        ),
        GestureDetector(
          onTap: () => widget.onNavigateToTab(3),
          child: Text(
            'See all',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: c.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _historyTile(ResumeAnalysisModel analysis, {required AppColors c}) {
    final statusColor = analysis.isCompleted
        ? _gradeColor(analysis.overallPercentage, c)
        : analysis.isFailed
        ? c.destructive
        : c.primary;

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
            color: c.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: c.border, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: c.mutedForeground.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: c.primary,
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
                        color: c.foreground,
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
                color: c.mutedForeground,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyPlaceholder({required AppColors c}) {
    return Container(
      height: 96.h,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Center(
        child: CircularProgressIndicator(color: c.primary),
      ),
    );
  }

  Widget _errorCard(String message, {required AppColors c}) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: c.mutedForeground,
            size: 28.sp,
          ),
          SizedBox(height: 10.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              color: c.mutedForeground,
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

  Widget _emptyHistory({required AppColors c}) {
    return Container(
      padding: EdgeInsets.all(20.sp),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Text(
        'No resumes analyzed yet',
        style: TextStyle(
          fontSize: 13.sp,
          color: c.mutedForeground,
        ),
      ),
    );
  }

  Color _gradeColor(int percentage, AppColors c) {
    if (percentage >= 80) return AppConstants.success;
    if (percentage >= 50) return c.primary;
    return c.destructive;
  }
}
