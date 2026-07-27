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
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final user = authState is Authenticated ? authState.user : null;
            return RefreshIndicator(
              onRefresh: _onRefresh,
              color: c.primary,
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
                        color: c.foreground,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _historySection(authState),
                    SizedBox(height: 24.h),
                    _logoutButton(authState),
                    SizedBox(height: 12.h),
                    _deleteAccountButton(user),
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
    final c = AppTheme.of(context);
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
                  color: c.primary,
                ),
              ),
              TextSpan(
                text: "nix",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: c.primary,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            'PRO',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: c.primaryForeground,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileHeader(UserModel? user) {
    final c = AppTheme.of(context);
    final hasPhoto = (user?.profilePics ?? '').isNotEmpty;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 22.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(3.sp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.border, width: 2),
            ),
            child: CircleAvatar(
              radius: 30.r,
              backgroundColor: c.muted,
              backgroundImage: hasPhoto ? NetworkImage(user!.profilePics!) : null,
              child: hasPhoto
                  ? null
                  : Text(
                      _initials(user?.fullname ?? ''),
                      style: TextStyle(
                        color: c.foreground,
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
                    color: c.foreground,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user?.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: c.mutedForeground,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: c.muted,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    _providerLabel(user?.provider),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: c.mutedForeground,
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
    final c = AppTheme.of(context);
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: c.primary, size: 18.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: c.foreground,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, color: c.mutedForeground),
          ),
        ],
      ),
    );
  }

  Widget _guestPromptBox(String message) {
    final c = AppTheme.of(context);
    return Container(
      padding: EdgeInsets.all(20.sp),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13.sp, color: c.mutedForeground),
      ),
    );
  }

  Widget _historySection(AuthState authState) {
    if (authState is! Authenticated) {
      return _guestPromptBox('Sign in to view your resume analysis history.');
    }
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      buildWhen: (previous, current) =>
          current is AnalysisHistoryLoaded ||
          current is AnalysisHistoryLoading ||
          current is AnalysisInitial ||
          current is AnalysisHistoryError,
      builder: (context, state) {
        final c = AppTheme.of(context);
        if (state is AnalysisHistoryError) {
          return Container(
            padding: EdgeInsets.all(16.sp),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: c.border, width: 1),
            ),
            child: Column(
              children: [
                Text(
                  state.message,
                  style: TextStyle(fontSize: 13.sp, color: c.mutedForeground),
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
                color: c.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: c.border, width: 1),
              ),
              child: Text(
                'No resumes analyzed yet',
                style: TextStyle(fontSize: 13.sp, color: c.mutedForeground),
              ),
            );
          }
          return Column(
            children: state.analyses.map(_historyTile).toList(),
          );
        }

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: CircularProgressIndicator(color: c.primary),
          ),
        );
      },
    );
  }

  Widget _historyTile(ResumeAnalysisModel analysis) {
    final c = AppTheme.of(context);
    final statusColor = analysis.isCompleted
        ? AppConstants.gradeColor(analysis.overallPercentage)
        : analysis.isFailed
            ? c.destructive
            : c.primary;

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
            color: c.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: c.border, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: .1),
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
                Icon(Icons.chevron_right, color: c.mutedForeground, size: 20.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutButton(AuthState authState) {
    final c = AppTheme.of(context);
    final isGuest = authState is! Authenticated;
    final color = isGuest ? c.primary : c.destructive;
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: OutlinedButton(
        onPressed: () => isGuest
            ? Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false)
            : _confirmLogout(context),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isGuest ? Icons.login_rounded : Icons.logout_rounded, color: color, size: 18.sp),
            SizedBox(width: 8.w),
            CustomText(
              text: isGuest ? 'Sign In' : 'Log Out',
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _deleteAccountButton(UserModel? user) {
    if (user == null) return const SizedBox.shrink();
    final c = AppTheme.of(context);
    return Center(
      child: TextButton(
        onPressed: () => _confirmDeleteAccount(context, user),
        child: Text(
          'Delete Account',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: c.destructive,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, UserModel user) async {
    final analysisCubit = context.read<AnalysisCubit>();
    final uploadCubit = context.read<UploadCubit>();
    final jobsCubit = context.read<JobsCubit>();
    final requiresPassword = user.provider != 'google' && user.provider != 'linkedin';

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(requiresPassword: requiresPassword),
    );

    if (deleted == true && context.mounted) {
      analysisCubit.reset();
      uploadCubit.reset();
      jobsCubit.reset();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final c = AppTheme.of(context);
    final authCubit = context.read<AuthCubit>();
    final analysisCubit = context.read<AnalysisCubit>();
    final uploadCubit = context.read<UploadCubit>();
    final jobsCubit = context.read<JobsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Log Out', style: TextStyle(color: c.destructive)),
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
}

class _DeleteAccountDialog extends StatefulWidget {
  final bool requiresPassword;

  const _DeleteAccountDialog({required this.requiresPassword});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    if (widget.requiresPassword && _passwordController.text.trim().isEmpty) {
      setState(() => _error = 'Password is required');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthCubit>().deleteAccount(
            password: widget.requiresPassword ? _passwordController.text.trim() : null,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      title: const Text('Delete Account'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will permanently delete your account, resume history, and analysis data. This cannot be undone.',
              style: TextStyle(fontSize: 13.sp, color: c.mutedForeground),
            ),
            if (widget.requiresPassword) ...[
              SizedBox(height: 16.h),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                enabled: !_loading,
                decoration: InputDecoration(
                  labelText: 'Confirm your password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              SizedBox(height: 10.h),
              Text(_error!, style: TextStyle(fontSize: 12.5.sp, color: c.destructive)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _loading ? null : _handleDelete,
          child: _loading
              ? SizedBox(
                  height: 16.h,
                  width: 16.h,
                  child: CircularProgressIndicator(strokeWidth: 2, color: c.destructive),
                )
              : Text(
                  'Delete',
                  style: TextStyle(color: c.destructive, fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}
