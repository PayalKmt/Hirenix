import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'analysis_state.dart';

class AnalysisCubit extends Cubit<AnalysisState> {
  AnalysisCubit() : super(const AnalysisInitial());

  Future<void> loadHistory() async {
    if (state is AnalysisHistoryLoading) return;
    emit(const AnalysisHistoryLoading());
    try {
      final result = await ApiService.getAnalysisHistory();
      if (result['success'] != true) {
        emit(AnalysisHistoryError(result['message'] ?? 'Failed to load history'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final analyses = (data['analyses'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ResumeAnalysisModel.fromJson)
          .toList();

      emit(AnalysisHistoryLoaded(analyses));
    } catch (e, stack) {
      debugPrint('Load history error: $e\n$stack');
      emit(const AnalysisHistoryError('Connection failed. Please try again.'));
    }
  }

  Future<void> loadAnalysisDetail(String analysisId) async {
    emit(const AnalysisDetailLoading());
    try {
      final result = await ApiService.getAnalysisById(analysisId);
      if (result['success'] != true) {
        emit(AnalysisDetailError(result['message'] ?? 'Failed to load analysis'));
        return;
      }

      final analysis = ResumeAnalysisModel.fromJson(result['data'] as Map<String, dynamic>);
      emit(AnalysisDetailLoaded(analysis));
    } catch (e, stack) {
      debugPrint('Load analysis detail error: $e\n$stack');
      emit(const AnalysisDetailError('Connection failed. Please try again.'));
    }
  }

  void reset() => emit(const AnalysisInitial());
}
