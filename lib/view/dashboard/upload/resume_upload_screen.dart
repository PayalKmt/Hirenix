import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/upload/upload_cubit.dart';
import 'package:hirenix/cubit/upload/upload_state.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/dashboard/upload/resume_analyzing_screen.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_text.dart';
import 'package:hirenix/view/widget/custom_top_bar.dart';
import 'package:svg_flutter/svg.dart';
import 'package:file_picker/file_picker.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  File? selectedFile;
  String? fileName;
  String experienceLevel = 'fresher';

  static const _experienceLevels = {
    'fresher': 'Fresher',
    'mid': 'Mid-Level',
    'senior': 'Senior',
  };

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              children: [
                const CustomTopBar(),
                SizedBox(height: 40.h),
                _headerSection(c),
                SizedBox(height: 40.h),
                _uploadSection(c),
                SizedBox(height: 30.h),
                selectedFile != null
                    ? Column(
                        children: [
                          _uploadedResumeCard(c),
                          SizedBox(height: 24.h),
                          _experienceLevelSelector(c),
                          SizedBox(height: 30.h),
                        ],
                      )
                    : SizedBox.shrink(),
                _bottomButtons(),
                SizedBox(height: 40.h),
                _proTipCard(c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerSection(AppColors c) {
    return Center(
      child: Column(
        children: [
          Text(
            "Optimize Your Career",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: c.foreground,
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            "Upload your resume to let our AI analyze and\nimprove your job matching score.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.5,
              color: c.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadSection(AppColors c) {
    return GestureDetector(
      onTap: pickFile,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: [6, 4],
          strokeWidth: 1,
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 40.w),
          color: c.border,
          radius: Radius.circular(4.r),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Icon(
                Icons.upload_file_outlined,
                size: 160.sp,
                color: c.mutedForeground.withValues(alpha: .035),
              ),
            ),
            Column(
              children: [
                Container(
                  height: 80.h,
                  width: 80.h,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: c.primary,
                    size: 34.sp,
                  ),
                ),

                SizedBox(height: 22.h),

                Text(
                  "Drop your file here or click to\nbrowse",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: c.foreground,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  "SUPPORTED: PDF, DOCX",
                  style: TextStyle(
                    fontSize: 12.sp,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                    color: c.mutedForeground.withValues(
                      alpha: .8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadedResumeCard(AppColors c) {
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.sp),
            decoration: BoxDecoration(
              color: c.mutedForeground.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.description_outlined,
              color: c.primary,
              size: 22.sp,
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName ?? "",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 4.h),

                Text(
                  "READY TO ANALYZE",
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.success,
                  ),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                selectedFile = null;
                fileName = null;
              });
            },
            child: CustomText(
              text: "REMOVE",
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: c.destructive,
            ),
          ),
        ],
      ),
    );
  }

  Widget _experienceLevelSelector(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Experience Level",
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: c.foreground,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: _experienceLevels.entries.map((entry) {
            final isSelected = experienceLevel == entry.key;
            final isLast = entry.key == _experienceLevels.keys.last;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : 10.w),
                child: GestureDetector(
                  onTap: () => setState(() => experienceLevel = entry.key),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? c.primary.withValues(alpha: .1)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? c.primary : c.border,
                      ),
                    ),
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? c.primary : c.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _bottomButtons() {
    return BlocBuilder<UploadCubit, UploadState>(
      builder: (context, state) {
        final isBusy = state is UploadInProgress || state is UploadAnalyzing;
        return Row(
          children: [
            Expanded(
              child: CustomButton(
                text: "Cancel",
                isOutlined: true,
                height: 50.h,
                onPressed: isBusy
                    ? null
                    : () => setState(() {
                        selectedFile = null;
                        fileName = null;
                      }),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: CustomButton(
                text: "Continue",
                height: 50.h,
                onPressed: (selectedFile == null || isBusy)
                    ? null
                    : () => _startAnalysis(context),
              ),
            ),
          ],
        );
      },
    );
  }

  void _startAnalysis(BuildContext context) {
    context.read<UploadCubit>().uploadAndAnalyze(
          selectedFile!,
          experienceLevel: experienceLevel,
        );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ResumeAnalyzingScreen()),
    );
  }

  Widget _proTipCard(AppColors c) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: c.mutedForeground.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: SvgPicture.asset(
              "assets/svg/pro_tip.svg",
              width: 22.w,
              height: 22.h,
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Pro Tip: ",
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: c.primary,
                    ),
                  ),
                  TextSpan(
                    text:
                        "Our AI processes PDF files 30% faster. Make sure your contact info is easily readable in the header!",
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.5,
                      color: c.mutedForeground.withValues(alpha: .9),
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

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
    );
    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        fileName = result.files.single.name;
      });
    }
  }
}
