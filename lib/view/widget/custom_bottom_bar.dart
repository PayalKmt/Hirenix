import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/home/home_screen.dart';
import 'package:hirenix/view/dashboard/jobs/jobs_screen.dart';
import 'package:hirenix/view/dashboard/profile/profile_screen.dart';
import 'package:hirenix/view/dashboard/upload/resume_upload_screen.dart';
import 'package:svg_flutter/svg.dart';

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

  void _goToTab(int index) => setState(() => currentPage = index);

  @override
  Widget build(BuildContext context) {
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: AppConstants.appBlackColor.withValues(alpha: .08),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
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
          color: isActive
              ? AppConstants.primaryColor.withValues(alpha: .12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: EdgeInsets.all(8.sp),
              decoration: BoxDecoration(
                gradient: isActive ? AppConstants.brandGradient : null,
                color: isActive ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: SvgPicture.asset(
                tab.icon,
                width: 20.sp,
                height: 20.sp,
                colorFilter: ColorFilter.mode(
                  isActive ? Colors.white : AppConstants.textSecondaryColor,
                  BlendMode.srcIn,
                ),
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
                    color: AppConstants.primaryColor,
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
