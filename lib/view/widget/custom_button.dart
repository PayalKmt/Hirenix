import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_text.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const CustomButton({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: onPressed == null ? 0.5 : 1.0,
        child: Container(
          height: 50.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppConstants.primaryColor,
            borderRadius: BorderRadius.circular(12.r),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF2F5BEA), Color(0xFF8E2DE2)],
            ),
          ),
          child: Center(
            child: CustomText(
              text: text,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppConstants.scaffoldBgColor,
            ),
          ),
        ),
      ),
    );
  }
}
