import 'package:flutter/material.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:svg_flutter/svg.dart';

class CustomBottomBar extends StatefulWidget {
  const CustomBottomBar({super.key});

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar> {
  int currentPage = 0;

  List<Widget> pages = [
    Center(child: Text("Home")),
    Center(child: Text("Upload")),
    Center(child: Text("Job")),
    Center(child: Text("Profile")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentPage],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppConstants.scaffoldBgColor,
        type: BottomNavigationBarType.shifting,
        mouseCursor: SystemMouseCursors.allScroll,
        currentIndex: currentPage,
        onTap: (value) {
          currentPage = value;
          setState(() {});
        },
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
    );
  }
}
