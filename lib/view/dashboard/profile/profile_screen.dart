import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/analysis/analysis_cubit.dart';
import 'package:hirenix/cubit/analysis/analysis_state.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/cubit/jobs/jobs_cubit.dart';
import 'package:hirenix/cubit/upload/upload_cubit.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';
import 'package:hirenix/model/response/user_model.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/upload/ats_score_detail_screen.dart';
import 'package:hirenix/view/widget/custom_text.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final user = authState is Authenticated ? authState.user : null;
            return RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppConstants.primaryColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brandHeader(),
                    SizedBox(height: 20.h),
                    _profileHeader(user),
                    SizedBox(height: 20.h),
                    _statsRow(),
                    SizedBox(height: 24.h),
                    Text(
                      'Resume History',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.appBlackColor,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _historySection(),
                    SizedBox(height: 24.h),
                    _logoutButton(),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Row(
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Hire",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
              TextSpan(
                text: "nix",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.secondaryColor,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            gradient: AppConstants.brandGradient,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            'PRO',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileHeader(UserModel? user) {
    final hasPhoto = (user?.profilePics ?? '').isNotEmpty;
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
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(3.sp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .5), width: 2),
            ),
            child: CircleAvatar(
              radius: 30.r,
              backgroundColor: Colors.white.withValues(alpha: .18),
              backgroundImage: hasPhoto ? NetworkImage(user!.profilePics!) : null,
              child: hasPhoto
                  ? null
                  : Text(
                      _initials(user?.fullname ?? ''),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                      ),
                    ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullname ?? 'Guest User',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user?.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.white.withValues(alpha: .82),
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    _providerLabel(user?.provider),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow() {
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      buildWhen: (previous, current) =>
          current is AnalysisHistoryLoaded ||
          current is AnalysisHistoryLoading ||
          current is AnalysisInitial ||
          current is AnalysisHistoryError,
      builder: (context, state) {
        int total = 0;
        int latestScore = 0;
        if (state is AnalysisHistoryLoaded) {
          total = state.analyses.length;
          latestScore = state.latestCompleted?.overallPercentage ?? 0;
        }
        return Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.description_outlined,
                label: 'Resumes Analyzed',
                value: '$total',
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _statCard(
                icon: Icons.trending_up_rounded,
                label: 'Latest Score',
                value: latestScore > 0 ? '$latestScore%' : '--',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({required IconData icon, required String label, required String value}) {
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: AppConstants.softShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: AppConstants.primaryColor, size: 18.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppConstants.appBlackColor,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, color: AppConstants.textSecondaryColor),
          ),
        ],
      ),
    );
  }

  Widget _historySection() {
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      buildWhen: (previous, current) =>
          current is AnalysisHistoryLoaded ||
          current is AnalysisHistoryLoading ||
          current is AnalysisInitial ||
          current is AnalysisHistoryError,
      builder: (context, state) {
        if (state is AnalysisHistoryError) {
          return Container(
            padding: EdgeInsets.all(16.sp),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: AppConstants.softShadow(),
            ),
            child: Column(
              children: [
                Text(
                  state.message,
                  style: TextStyle(fontSize: 13.sp, color: AppConstants.textSecondaryColor),
                ),
                SizedBox(height: 8.h),
                TextButton(
                  onPressed: () => context.read<AnalysisCubit>().loadHistory(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is AnalysisHistoryLoaded) {
          if (state.analyses.isEmpty) {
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
                style: TextStyle(fontSize: 13.sp, color: AppConstants.textSecondaryColor),
              ),
            );
          }
          return Column(
            children: state.analyses.map(_historyTile).toList(),
          );
        }

        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(color: AppConstants.primaryColor),
          ),
        );
      },
    );
  }

  Widget _historyTile(ResumeAnalysisModel analysis) {
    final statusColor = analysis.isCompleted
        ? _gradeColor(analysis.overallPercentage)
        : analysis.isFailed
            ? AppConstants.appRedColor
            : AppConstants.secondaryColor;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: GestureDetector(
        onTap: analysis.isCompleted
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AtsScoreDetailScreen(analysisId: analysis.id),
                  ),
                )
            : null,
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
                      analysis.isCompleted
                          ? '${analysis.overallPercentage}% • Grade ${analysis.overallGrade}'
                          : analysis.isFailed
                              ? 'Analysis failed'
                              : 'Analyzing...',
                      style: TextStyle(fontSize: 12.sp, color: statusColor, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              if (analysis.isCompleted)
                Icon(Icons.chevron_right, color: AppConstants.textSecondaryColor, size: 20.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: OutlinedButton(
        onPressed: () => _confirmLogout(context),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppConstants.appRedColor.withValues(alpha: .4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: AppConstants.appRedColor, size: 18.sp),
            SizedBox(width: 8.w),
            CustomText(
              text: 'Log Out',
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppConstants.appRedColor,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final analysisCubit = context.read<AnalysisCubit>();
    final uploadCubit = context.read<UploadCubit>();
    final jobsCubit = context.read<JobsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Log Out', style: TextStyle(color: AppConstants.appRedColor)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await authCubit.logout();
      analysisCubit.reset();
      uploadCubit.reset();
      jobsCubit.reset();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _providerLabel(String? provider) {
    switch (provider) {
      case 'google':
        return 'GOOGLE ACCOUNT';
      case 'linkedin':
        return 'LINKEDIN ACCOUNT';
      default:
        return 'EMAIL ACCOUNT';
    }
  }

  Color _gradeColor(int percentage) {
    if (percentage >= 80) return AppConstants.successColor;
    if (percentage >= 50) return AppConstants.primaryColor;
    return AppConstants.appRedColor;
  }
}
