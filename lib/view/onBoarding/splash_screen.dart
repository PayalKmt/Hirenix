import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/service/session_storage.dart';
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
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final minSplashDelay = Future.delayed(const Duration(seconds: 2));
    final authCubit = context.read<AuthCubit>();

    await authCubit.tryAutoLogin();
    await minSplashDelay;
    if (!mounted) return;

    if (authCubit.state is Authenticated) {
      Navigator.pushNamedAndRemoveUntil(context, '/bottom_bar', (route) => false);
      return;
    }

    final seenOnboarding = await SessionStorage.hasSeenOnboarding();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      seenOnboarding ? '/login' : '/onboarding',
      (route) => false,
    );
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
