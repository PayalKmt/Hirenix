import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushNamed(context, '/onboarding');
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 200.w,
                width: 200.w,
                child: Image.asset("assets/png/logo.png", fit: BoxFit.contain),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Hire",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    TextSpan(
                      text: "nix",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              CustomText(
                text: "Build ATS-Ready Resumes with AI",
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppConstants.appBlackColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
