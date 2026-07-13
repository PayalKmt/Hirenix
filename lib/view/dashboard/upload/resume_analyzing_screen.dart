import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/upload/upload_cubit.dart';
import 'package:hirenix/cubit/upload/upload_state.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/upload/ats_score_detail_screen.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_top_bar.dart';

class ResumeAnalyzingScreen extends StatefulWidget {
  const ResumeAnalyzingScreen({super.key});

  @override
  State<ResumeAnalyzingScreen> createState() => _ResumeAnalyzingScreenState();
}

class _ResumeAnalyzingScreenState extends State<ResumeAnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocListener<UploadCubit, UploadState>(
          listener: (context, state) {
            if (state is UploadCompleted && !_navigated) {
              _navigated = true;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AtsScoreDetailScreen(analysisId: state.analysis.id),
                ),
              );
            }
          },
          child: BlocBuilder<UploadCubit, UploadState>(
            builder: (context, state) {
              if (state is UploadFailed) {
                return _failedView(state);
              }
              return _progressView(state);
            },
          ),
        ),
      ),
    );
  }

  Widget _progressView(UploadState state) {
    final isUploading = state is UploadInProgress;
    final uploadProgress = isUploading ? state.progress : 1.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          const CustomTopBar(),
          SizedBox(height: 50.h),
          _processingCard(),
          const Spacer(),
          _analyzingAnimation(),
          SizedBox(height: 60.h),
          _titleSection(isUploading),
          SizedBox(height: 60.h),
          _progressSection(isUploading, uploadProgress),
          SizedBox(height: 90.h),
        ],
      ),
    );
  }

  Widget _processingCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppConstants.scaffoldBgColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppConstants.textSecondaryColor.withValues(alpha: .15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F1FF),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.description_outlined,
              color: AppConstants.primaryColor,
              size: 22.sp,
            ),
          ),

          SizedBox(width: 10.w),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Processing",
                style: TextStyle(fontSize: 14.sp, color: Colors.grey),
              ),

              SizedBox(height: 2.h),

              Text(
                "Your resume",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _analyzingAnimation() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * pi,
          child: Container(
            height: 200.h,
            width: 200.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppConstants.secondaryColor.withValues(alpha: .15),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Container(
                height: 120.h,
                width: 120.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppConstants.secondaryColor.withValues(alpha: .08),
                  ),
                ),
                child: Center(
                  child: Container(
                    height: 62.h,
                    width: 62.w,
                    decoration: BoxDecoration(
                      color: AppConstants.secondaryColor,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppConstants.secondaryColor.withValues(
                            alpha: .3,
                          ),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: AppConstants.scaffoldBgColor,
                      size: 28.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _titleSection(bool isUploading) {
    return Column(
      children: [
        Text(
          isUploading ? "Uploading your resume..." : "Analyzing your resume...",
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: AppConstants.appBlackColor,
          ),
        ),

        SizedBox(height: 12.h),

        Text(
          isUploading
              ? "Sending your file securely to our server"
              : "Checking keywords, formatting, and impact",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.sp,
            height: 1.5,
            color: AppConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _progressSection(bool isUploading, double progress) {
    final steps = isUploading
        ? ["Uploading"]
        : ["Structure", "Keywords", "Strategy"];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.h),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: isUploading ? progress : null,
              minHeight: 7.h,
              backgroundColor: AppConstants.scaffoldBgColor,
              valueColor: const AlwaysStoppedAnimation(
                AppConstants.secondaryColor,
              ),
            ),
          ),

          SizedBox(height: 14.h),

          if (isUploading)
            Text(
              "${(progress * 100).round()}%",
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.secondaryColor,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: steps
                  .map(
                    (step) => Text(
                      step,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.secondaryColor,
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _failedView(UploadFailed state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          const CustomTopBar(),
          const Spacer(),
          Container(
            padding: EdgeInsets.all(20.sp),
            decoration: BoxDecoration(
              color: AppConstants.appRedColor.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              color: AppConstants.appRedColor,
              size: 40.sp,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "Analysis Failed",
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: AppConstants.appBlackColor,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            state.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textSecondaryColor,
              height: 1.5,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: "Go Back",
                  isOutlined: true,
                  height: 50.h,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              if (state.fileId != null) ...[
                SizedBox(width: 14.w),
                Expanded(
                  child: CustomButton(
                    text: "Retry",
                    height: 50.h,
                    onPressed: () =>
                        context.read<UploadCubit>().retryAnalysis(state.fileId!),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
