import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_app_bar.dart';
import 'package:hirenix/view/widget/custom_text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBar().appBar,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
          child: Column(
            mainAxisAlignment: .center,
            children: [_topBar(), _formFeild()],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        CustomText(
          text: "Welcome Back",
          fontSize: 25.sp,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 12.h),
        CustomText(
          text: "Elevate your career journey with AI-powered precision.",
          fontSize: 16.sp,
        ),
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _formFeild() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        CustomText(
          text: 'Phone Number',
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 12.h),
        TextFormField(
          decoration: InputDecoration(
            hintText: 'Enter your phone number',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
      ],
    );
  }
}
