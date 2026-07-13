import 'package:flutter/material.dart';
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

class _CustomBottomBarState extends State<CustomBottomBar> {
  int currentPage = 0;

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
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppConstants.appBlackColor.withValues(alpha: .06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.shifting,
          mouseCursor: SystemMouseCursors.allScroll,
          currentIndex: currentPage,
          onTap: _goToTab,
          selectedItemColor: AppConstants.primaryColor,
          unselectedItemColor: AppConstants.textSecondaryColor,
          selectedLabelStyle: TextStyle(
            color: AppConstants.primaryColor,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: TextStyle(
            color: AppConstants.textSecondaryColor,
            fontWeight: FontWeight.w500,
          ),
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                "assets/svg/home_icon.svg",
                colorFilter: ColorFilter.mode(
                  currentPage == 0
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondaryColor,
                  BlendMode.srcIn,
                ),
              ),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                "assets/svg/upload_icon.svg",
                colorFilter: ColorFilter.mode(
                  currentPage == 1
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondaryColor,
                  BlendMode.srcIn,
                ),
              ),
              label: "Upload",
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                "assets/svg/job_icon.svg",
                colorFilter: ColorFilter.mode(
                  currentPage == 2
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondaryColor,
                  BlendMode.srcIn,
                ),
              ),
              label: "Jobs",
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                "assets/svg/profile_icon.svg",
                colorFilter: ColorFilter.mode(
                  currentPage == 3
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondaryColor,
                  BlendMode.srcIn,
                ),
              ),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
