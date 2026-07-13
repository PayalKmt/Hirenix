import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/analysis/analysis_cubit.dart';
import 'package:hirenix/cubit/analysis/analysis_state.dart';
import 'package:hirenix/cubit/jobs/jobs_cubit.dart';
import 'package:hirenix/cubit/jobs/jobs_state.dart';
import 'package:hirenix/model/response/job_model.dart';
import 'package:hirenix/utils/app_constants.dart';
import 'package:hirenix/view/widget/custom_button.dart';
import 'package:hirenix/view/widget/custom_top_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class JobsScreen extends StatefulWidget {
  final void Function(int index) onNavigateToTab;

  const JobsScreen({super.key, required this.onNavigateToTab});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  String? _requestedForAnalysisId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  void _bootstrap() {
    final analysisState = context.read<AnalysisCubit>().state;
    if (analysisState is AnalysisHistoryLoaded) {
      _maybeLoadJobs(analysisState);
    } else {
      context.read<AnalysisCubit>().loadHistory();
    }
  }

  void _maybeLoadJobs(AnalysisHistoryLoaded state) {
    final latest = state.latestCompleted;
    if (latest == null) return;
    if (_requestedForAnalysisId == latest.id) return;
    _requestedForAnalysisId = latest.id;
    context.read<JobsCubit>().loadJobMatches(latest.id);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: MultiBlocListener(
          listeners: [
            BlocListener<AnalysisCubit, AnalysisState>(
              listener: (context, state) {
                if (state is AnalysisHistoryLoaded) {
                  _maybeLoadJobs(state);
                }
              },
            ),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomTopBar(),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.sp),
                      decoration: BoxDecoration(
                        color: AppConstants.tealAccentColor.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.work_outline_rounded,
                        color: AppConstants.tealAccentColor,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Job Matches',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.appBlackColor,
                            ),
                          ),
                          Text(
                            'Curated openings based on your latest resume',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: AppConstants.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                Expanded(child: _body()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      buildWhen: (previous, current) =>
          current is AnalysisHistoryLoading ||
          current is AnalysisHistoryLoaded ||
          current is AnalysisHistoryError ||
          current is AnalysisInitial,
      builder: (context, analysisState) {
        if (analysisState is AnalysisHistoryError) {
          return _messageCard(
            icon: Icons.wifi_off_rounded,
            title: 'Could not load your resumes',
            subtitle: analysisState.message,
            actionLabel: 'Retry',
            onAction: () => context.read<AnalysisCubit>().loadHistory(),
          );
        }

        if (analysisState is AnalysisHistoryLoaded) {
          if (analysisState.latestCompleted == null) {
            return _messageCard(
              icon: Icons.description_outlined,
              title: 'No analyzed resume yet',
              subtitle: 'Upload and analyze a resume to see job matches tailored to you.',
              actionLabel: 'Upload Resume',
              onAction: () => widget.onNavigateToTab(1),
            );
          }
          return _jobsList();
        }

        return const Center(
          child: CircularProgressIndicator(color: AppConstants.tealAccentColor),
        );
      },
    );
  }

  Widget _jobsList() {
    return BlocBuilder<JobsCubit, JobsState>(
      builder: (context, state) {
        if (state is JobsError) {
          return _messageCard(
            icon: Icons.error_outline_rounded,
            title: 'Could not load job matches',
            subtitle: state.message,
            actionLabel: 'Retry',
            onAction: () {
              final analysisState = context.read<AnalysisCubit>().state;
              if (analysisState is AnalysisHistoryLoaded) {
                final latest = analysisState.latestCompleted;
                if (latest != null) {
                  context.read<JobsCubit>().loadJobMatches(latest.id, force: true);
                }
              }
            },
          );
        }

        if (state is JobsLoaded) {
          if (state.jobs.isEmpty) {
            return _messageCard(
              icon: Icons.search_off_rounded,
              title: 'No matching jobs found',
              subtitle: 'We could not find live openings for your profile right now. Please check back later.',
            );
          }
          return RefreshIndicator(
            color: AppConstants.tealAccentColor,
            onRefresh: () => context.read<JobsCubit>().loadJobMatches(
                  state.analysisId,
                  force: true,
                ),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: state.jobs.length,
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) => _jobCard(state.jobs[index]),
            ),
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: AppConstants.tealAccentColor),
        );
      },
    );
  }

  Widget _jobCard(JobModel job) {
    return Container(
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: AppConstants.softShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44.h,
                width: 44.h,
                decoration: BoxDecoration(
                  color: AppConstants.textSecondaryColor.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                clipBehavior: Clip.antiAlias,
                child: (job.companyLogo ?? '').isNotEmpty
                    ? Image.network(
                        job.companyLogo!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.apartment_rounded,
                          color: AppConstants.primaryColor,
                          size: 20.sp,
                        ),
                      )
                    : Icon(
                        Icons.apartment_rounded,
                        color: AppConstants.primaryColor,
                        size: 20.sp,
                      ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.appBlackColor,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      job.company,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppConstants.textSecondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (job.isRemote) _tag('Remote', AppConstants.successColor),
              if ((job.employmentType ?? '').isNotEmpty)
                _tag(job.employmentType!, AppConstants.secondaryColor),
              if ((job.location ?? '').isNotEmpty)
                _tag(job.location!, AppConstants.primaryColor),
            ],
          ),
          if ((job.salary ?? '').isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              job.salary!,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.successColor,
              ),
            ),
          ],
          SizedBox(height: 14.h),
          if ((job.applyLink ?? '').isNotEmpty)
            CustomButton(
              text: 'Apply Now',
              height: 44.h,
              icon: Icons.north_east_rounded,
              onPressed: () => _openLink(job.applyLink!),
            )
          else
            Text(
              'No direct apply link available',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textSecondaryColor,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _messageCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(18.sp),
              decoration: BoxDecoration(
                color: AppConstants.tealAccentColor.withValues(alpha: .1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppConstants.tealAccentColor, size: 30.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppConstants.appBlackColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppConstants.textSecondaryColor,
                height: 1.5,
              ),
            ),
            if (actionLabel != null) ...[
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.tealAccentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                ),
                child: Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the job link.')),
        );
      }
    }
  }
}
