import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'upload_state.dart';

class UploadCubit extends Cubit<UploadState> {
  UploadCubit() : super(const UploadInitial());

  static const _maxPollAttempts = 30;
  static const _pollInterval = Duration(seconds: 2);

  Future<void> uploadAndAnalyze(
    File file, {
    String experienceLevel = 'fresher',
  }) async {
    emit(const UploadInProgress(0));
    try {
      final result = await ApiService.uploadResume(
        file: file,
        experienceLevel: experienceLevel,
        onProgress: (progress) => emit(UploadInProgress(progress)),
      );

      if (result['success'] != true) {
        emit(UploadFailed(result['message'] ?? 'Upload failed'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final analysisId = data['analysisId'] as String;
      final fileId = data['fileId'] as String?;

      emit(UploadAnalyzing(analysisId));
      await _pollAnalysis(analysisId, fileId: fileId);
    } catch (e, stack) {
      debugPrint('Upload error: $e\n$stack');
      emit(const UploadFailed('Connection failed. Please try again.'));
    }
  }

  Future<void> retryAnalysis(
    String fileId, {
    String experienceLevel = 'fresher',
  }) async {
    emit(const UploadInProgress(1));
    try {
      final result = await ApiService.retriggerAnalysis(
        fileId: fileId,
        experienceLevel: experienceLevel,
      );

      if (result['success'] != true) {
        emit(UploadFailed(result['message'] ?? 'Failed to retry analysis', fileId: fileId));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final analysisId = data['analysisId'] as String;

      emit(UploadAnalyzing(analysisId));
      await _pollAnalysis(analysisId, fileId: fileId);
    } catch (e, stack) {
      debugPrint('Retry analysis error: $e\n$stack');
      emit(UploadFailed('Connection failed. Please try again.', fileId: fileId));
    }
  }

  Future<void> _pollAnalysis(
    String analysisId, {
    String? fileId,
    int attempt = 0,
  }) async {
    if (isClosed) return;

    if (attempt >= _maxPollAttempts) {
      emit(UploadFailed(
        'Analysis is taking longer than expected. Please check back later.',
        fileId: fileId,
      ));
      return;
    }

    try {
      final result = await ApiService.getAnalysisById(analysisId);
      if (result['success'] != true) {
        emit(UploadFailed(result['message'] ?? 'Failed to fetch analysis status', fileId: fileId));
        return;
      }

      final analysis = ResumeAnalysisModel.fromJson(result['data'] as Map<String, dynamic>);

      if (analysis.isCompleted) {
        emit(UploadCompleted(analysis));
        return;
      }

      if (analysis.isFailed) {
        emit(UploadFailed(analysis.errorMessage ?? 'Analysis failed', fileId: fileId));
        return;
      }

      await Future.delayed(_pollInterval);
      await _pollAnalysis(analysisId, fileId: fileId, attempt: attempt + 1);
    } catch (e, stack) {
      debugPrint('Poll analysis error: $e\n$stack');
      emit(UploadFailed('Connection failed while checking analysis status.', fileId: fileId));
    }
  }

  void reset() => emit(const UploadInitial());
}
