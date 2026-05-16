import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';

class CustomAppBar {
  AppBar appBar = AppBar(
    backgroundColor: AppConstants.scaffoldBgColor,
    automaticallyImplyLeading: false,
    title: RichText(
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
  );
}
