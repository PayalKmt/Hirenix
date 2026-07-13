import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/job_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'jobs_state.dart';

class JobsCubit extends Cubit<JobsState> {
  JobsCubit() : super(const JobsInitial());

  String? _loadedForAnalysisId;

  Future<void> loadJobMatches(String analysisId, {bool force = false}) async {
    if (!force && _loadedForAnalysisId == analysisId && state is JobsLoaded) {
      return;
    }

    emit(const JobsLoading());
    try {
      final result = await ApiService.getJobMatches(analysisId);
      if (result['success'] != true) {
        emit(JobsError(result['message'] ?? 'Failed to load job matches'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final jobs = (data['jobs'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(JobModel.fromJson)
          .toList();
      final roles = (data['detectedRoles'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();

      _loadedForAnalysisId = analysisId;
      emit(JobsLoaded(jobs: jobs, detectedRoles: roles, analysisId: analysisId));
    } catch (e, stack) {
      debugPrint('Load job matches error: $e\n$stack');
      emit(const JobsError('Connection failed. Please try again.'));
    }
  }

  void reset() {
    _loadedForAnalysisId = null;
    emit(const JobsInitial());
  }
}
