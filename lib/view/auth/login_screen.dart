import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/auth/signup_screen.dart';
import 'package:hirenix/view/widget/custom_app_bar.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phoneController = TextEditingController();
  final countryCode = "+91";

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar().appBar,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is OtpSent) {
            _showOtpBottomSheet(state.verificationId);
          } else if (state is Authenticated) {
            if (state.isNewUser) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<AuthCubit>(),
                    child: const SignUpScreen(),
                  ),
                ),
              );
} else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Welcome back, ${state.user.name.isEmpty ? state.user.phone : state.user.name}!'))
              );
              Navigator.pushNamedAndRemoveUntil(context, '/upload_resume', (route) => false);
            }
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<AuthCubit>().reset();
          }
        },
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _topBar(),
                  SizedBox(height: 35.h),
                  _formField(),
                  SizedBox(height: 30.h),
                  _submitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 50.h),
        CustomText(
          text: "Welcome Back",
          fontSize: 30.sp,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 10.h),
        CustomText(
          text: "Elevate your career journey with AI-powered precision.",
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xff474747),
        ),
      ],
    );
  }

  Widget _formField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Phone Number",
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        SizedBox(height: 10.h),
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              enabled: !isLoading,
              decoration: InputDecoration(
                hintText: "Enter your phone number",
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xffA7A7A7),
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.w),
                  child: CustomText(
                    text: countryCode,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: 40.w,
                  minHeight: 24.h,
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 16.h,
                  horizontal: 16.w,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(37.sp),
                  borderSide: const BorderSide(color: Color(0xffCBCBCB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(37.sp),
                  borderSide: BorderSide(color: AppConstants.primaryColor),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(37.sp),
                  borderSide: const BorderSide(color: Color(0xffCBCBCB)),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _submitButton() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return CustomButton(
          text: isLoading ? "Sending OTP..." : "Continue",
          onPressed: isLoading
              ? null
              : () {
                  final phone = phoneController.text.trim();
                  if (phone.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter phone number')),
                    );
                    return;
                  }
                  context.read<AuthCubit>().sendOtp("$countryCode$phone");
                },
        );
      },
    );
  }

  void _showOtpBottomSheet(String verificationId) {
    final otpController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.sp)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: context.read<AuthCubit>(),
          child: BlocListener<AuthCubit, AuthState>(
            listener: (ctx, state) {
              if (state is Authenticated || state is AuthVerified) {
                Navigator.pop(ctx);
              } else if (state is AuthError) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 32.h + MediaQuery.of(sheetContext).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 60.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xffCBCBCB),
                        borderRadius: BorderRadius.circular(2.sp),
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  CustomText(
                    text: "Verify Phone",
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: 10.h),
                  CustomText(
                    text: "Enter the OTP sent to ${phoneController.text}",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xff474747),
                  ),
                  SizedBox(height: 30.h),
                  TextFormField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      hintText: "Enter OTP",
                      counterText: "",
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xffA7A7A7),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 16.h,
                        horizontal: 16.w,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(37.sp),
                        borderSide: const BorderSide(color: Color(0xffCBCBCB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(37.sp),
                        borderSide: BorderSide(color: AppConstants.primaryColor),
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (ctx, state) {
                      final isLoading = state is AuthLoading;
                      return CustomButton(
                        text: isLoading ? "Verifying..." : "Verify OTP",
                        onPressed: isLoading
                            ? null
                            : () {
                                final otp = otpController.text.trim();
                                if (otp.length != 6) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a valid 6-digit OTP'),
                                    ),
                                  );
                                  return;
                                }
                                ctx.read<AuthCubit>().verifyOtp(otp, verificationId);
                              },
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
