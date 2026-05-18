import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(),
        body: Column(
          children: [
            _topBar(),
            SizedBox(height: 20.h),
            _headerSection(),
            SizedBox(height: 20.h),
            _uploadSection(),
            SizedBox(height: 20.h),
            _bottomButtons(),
            SizedBox(height: 20.h),
            _proTipCard(),
          ],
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
            Icon(
              Icons.auto_awesome,
              color: const Color(0xFF5B4DFF),
              size: 20.sp,
            ),
            SizedBox(width: 6.w),
            Text(
              "ResumeAI",
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4DFF),
              ),
            ),
          ],
        ),

        CircleAvatar(
          radius: 18.r,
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
              fontSize: 30.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            "Upload your resume to let our AI analyze and\nimprove your job matching score.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 35.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Container(
            height: 70.h,
            width: 70.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Icon(
              Icons.cloud_upload_outlined,
              color: const Color(0xFF5B4DFF),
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
              color: const Color(0xFF111827),
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            "SUPPORTED: PDF, DOCX",
            style: TextStyle(
              fontSize: 12.sp,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadedResumeCard() {
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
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
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4FF),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: const Color(0xFF5B4DFF),
                  size: 24.sp,
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "My_Resume_2024.pdf",
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    Text(
                      "UPLOADING (60%)",
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5B4DFF),
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                "1.2MB",
                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade500),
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
                    value: 0.6,
                    minHeight: 6.h,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF5B4DFF)),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              Text(
                "REMOVE",
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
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
          child: Container(
            height: 55.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: Text(
                "Cancel",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 14.w),

        Expanded(
          child: Container(
            height: 55.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              gradient: const LinearGradient(
                colors: [Color(0xFF2F5BEA), Color(0xFF8E2DE2)],
              ),
            ),
            child: Center(
              child: Text(
                "Continue",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _proTipCard() {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4FF),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.tips_and_updates_outlined,
              color: const Color(0xFF8E2DE2),
              size: 22.sp,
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
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8E2DE2),
                    ),
                  ),
                  TextSpan(
                    text:
                        "Our AI processes PDF files 30% faster. Make sure your contact info is easily readable in the header!",
                    style: TextStyle(
                      fontSize: 14.sp,
                      height: 1.5,
                      color: Colors.grey.shade700,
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
}
