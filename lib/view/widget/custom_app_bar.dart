import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';

class CustomAppBar {
  static AppBar build(BuildContext context) {
    final c = AppTheme.of(context);
    return AppBar(
      backgroundColor: c.background,
      automaticallyImplyLeading: false,
      title: Text(
        "HireNix",
        style: TextStyle(
          fontSize: 25.sp,
          fontWeight: FontWeight.bold,
          color: c.primary,
        ),
      ),
    );
  }
}
