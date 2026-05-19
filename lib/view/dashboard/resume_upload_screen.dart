import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_text.dart';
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
  double fileUploadProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            children: [
              _topBar(),
              SizedBox(height: 40.h),
              _headerSection(),
              SizedBox(height: 40.h),
              _uploadSection(),
              SizedBox(height: 45.h),
              selectedFile != null
                  ? Column(
                      children: [
                        _uploadedResumeCard(),
                        SizedBox(height: 40.h),
                      ],
                    )
                  : SizedBox.shrink(),
              _bottomButtons(),
              SizedBox(height: 40.h),
              _proTipCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Icon(
            //   Icons.auto_awesome,
            //   color: const Color(0xFF5B4DFF),
            //   size: 20.sp,
            // ),
            // SizedBox(width: 8.w),
            Text(
              "HireNix",
              style: TextStyle(
                fontSize: 26.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4DFF),
              ),
            ),
          ],
        ),

        CircleAvatar(
          radius: 24.r,
          backgroundImage: const NetworkImage(
            "https://i.pravatar.cc/150?img=12",
          ),
        ),
      ],
    );
  }

  Widget _headerSection() {
    return Center(
      child: Column(
        children: [
          Text(
            "Optimize Your Career",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            "Upload your resume to let our AI analyze and\nimprove your job matching score.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.5,
              color: AppConstants.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadSection() {
    return GestureDetector(
      onTap: pickFile,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: [6, 4],
          strokeWidth: 1,
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 40.w),
          color: AppConstants.textSecondaryColor.withValues(alpha: .5),
          radius: Radius.circular(12.r),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Icon(
                Icons.upload_file_outlined,
                size: 160.sp,
                color: AppConstants.textSecondaryColor.withValues(alpha: .035),
              ),
            ),
            Column(
              children: [
                Container(
                  height: 80.h,
                  width: 80.h,
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(60.r),
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: AppConstants.primaryColor,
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
                    color: AppConstants.textPrimaryColor,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  "SUPPORTED: PDF, DOCX",
                  style: TextStyle(
                    fontSize: 12.sp,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textSecondaryColor.withValues(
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

  Widget _uploadedResumeCard() {
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: AppConstants.scaffoldBgColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppConstants.textSecondaryColor.withValues(alpha: .2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppConstants.appBlackColor.withValues(alpha: .15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppConstants.textSecondaryColor.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: AppConstants.primaryColor,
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
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    Text(
                      "UPLOADING (${(fileUploadProgress * 100).round()}%)",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                "1.2MB",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor.withValues(alpha: .5),
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: LinearProgressIndicator(
                    value: fileUploadProgress,
                    minHeight: 6.h,
                    backgroundColor: AppConstants.textSecondaryColor.withValues(
                      alpha: .1,
                    ),
                    valueColor: AlwaysStoppedAnimation(
                      AppConstants.primaryColor,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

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
                  color: AppConstants.appRedColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: "Cancel",
            isOutlined: true,
            height: 50.h,
            onPressed: () {},
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: CustomButton(text: "Continue", height: 50.h, onPressed: () {}),
        ),
      ],
    );
  }

  Widget _proTipCard() {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppConstants.scaffoldBgColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppConstants.textSecondaryColor.withValues(alpha: .1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: AppConstants.textSecondaryColor.withValues(alpha: .05),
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
                      color: AppConstants.secondaryColor,
                    ),
                  ),
                  TextSpan(
                    text:
                        "Our AI processes PDF files 30% faster. Make sure your contact info is easily readable in the header!",
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.5,
                      color: AppConstants.textSecondaryColor.withValues(
                        alpha: .9,
                      ),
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
