import 'package:hirenix/service/session_storage.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<double> _progressValues = [0.33, 0.66, 1.0];

  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/png/onboarding_one.png',
      'title': 'Upload Your Resume',
      'description':
          'Easily import your resume in PDF or DOCX format to get started with your personalized AI career co-pilot.',
    },
    {
      'image': 'assets/png/onboarding_two.png',
      'title': 'Get AI Feedback & ATS Score',
      'description':
          'Our AI analyzes your resume and gives you a score compatible with top ATS systems.',
    },
    {
      'image': 'assets/png/onboarding_third.png',
      'title': 'Discover Jobs That Match You',
      'description':
          'Receive personalized job recommendations based on your skills and experience.',
    },
  ];

  void _onNextTap() {
    if (_currentPage < _pages.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      SessionStorage.setSeenOnboarding();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBgColor,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return Center(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 24.w),
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Image.asset(
                    _pages[index]['image']!,
                    height: 220.h,
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),

          Positioned(
            bottom: 30.h,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Column(
                      key: ValueKey(_currentPage),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: _pages[_currentPage]['title']!,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.appBlackColor,
                        ),
                        SizedBox(height: 10.h),
                        CustomText(
                          text: _pages[_currentPage]['description']!,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppConstants.appBlackColor.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30.h),

                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: _onNextTap,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 62.h,
                            width: 62.h,
                            child: CircularProgressIndicator(
                              value: _progressValues[_currentPage],
                              strokeWidth: 2.5,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.grey.withValues(
                                alpha: 0.3,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppConstants.primaryColor,
                              ),
                            ),
                          ),
                          Container(
                            height: 48.h,
                            width: 48.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppConstants.primaryColor,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.arrow_forward_ios,
                                size: 16.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 50.h,
            left: 24.w,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Hire",
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text: "nix",
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
