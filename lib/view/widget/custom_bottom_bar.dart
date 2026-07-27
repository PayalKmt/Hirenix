import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/home/home_screen.dart';
import 'package:hirenix/view/dashboard/jobs/jobs_screen.dart';
import 'package:hirenix/view/dashboard/profile/profile_screen.dart';
import 'package:hirenix/view/dashboard/upload/resume_upload_screen.dart';
import 'package:svg_flutter/svg.dart';

/// Tab indices that require a signed-in user (Upload, Jobs).
const _authRequiredTabs = {1, 2};

class CustomBottomBar extends StatefulWidget {
  const CustomBottomBar({super.key});

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar>
    with TickerProviderStateMixin {
  int currentPage = 0;

  final List<_TabItem> _tabs = const [
    _TabItem(icon: "assets/svg/home_icon.svg", label: "Home"),
    _TabItem(icon: "assets/svg/upload_icon.svg", label: "Upload"),
    _TabItem(icon: "assets/svg/job_icon.svg", label: "Jobs"),
    _TabItem(icon: "assets/svg/profile_icon.svg", label: "Profile"),
  ];

  void _goToTab(int index) {
    if (_authRequiredTabs.contains(index) &&
        context.read<AuthCubit>().state is! Authenticated) {
      _promptSignIn();
      return;
    }
    setState(() => currentPage = index);
  }

  Future<void> _promptSignIn() async {
    final c = AppTheme.of(context);
    final goSignIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        title: const Text('Sign In Required'),
        content: const Text(
          'Please sign in or create an account to upload, analyze, or search for jobs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Sign In',
              style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (goSignIn == true && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: currentPage,
        children: [
          HomeScreen(onNavigateToTab: _goToTab),
          const ResumeUploadScreen(),
          JobsScreen(onNavigateToTab: _goToTab),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.fromLTRB(8.w, 0, 8.w, 10.h),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: c.border, width: 1),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_tabs.length, (i) => _buildTabItem(i)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(int index) {
    final c = AppTheme.of(context);
    final isActive = currentPage == index;
    final tab = _tabs[index];

    return GestureDetector(
      onTap: () => _goToTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16.w : 8.w,
          vertical: 8.h,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          border: isActive
              ? Border(top: BorderSide(color: c.primary, width: 2))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              tab.icon,
              width: 20.sp,
              height: 20.sp,
              colorFilter: ColorFilter.mode(
                isActive ? c.primary : c.mutedForeground.withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
            if (isActive)
              Padding(
                padding: EdgeInsets.only(left: 6.w),
                child: Text(
                  tab.label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: c.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final String icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}
