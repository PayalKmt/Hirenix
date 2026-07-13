import 'package:equatable/equatable.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';

abstract class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitial extends AnalysisState {
  const AnalysisInitial();
}

class AnalysisHistoryLoading extends AnalysisState {
  const AnalysisHistoryLoading();
}

class AnalysisHistoryLoaded extends AnalysisState {
  final List<ResumeAnalysisModel> analyses;

  const AnalysisHistoryLoaded(this.analyses);

  ResumeAnalysisModel? get latestCompleted {
    for (final analysis in analyses) {
      if (analysis.isCompleted) return analysis;
    }
    return null;
  }

  @override
  List<Object?> get props => [analyses];
}

class AnalysisHistoryError extends AnalysisState {
  final String message;

  const AnalysisHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class AnalysisDetailLoading extends AnalysisState {
  const AnalysisDetailLoading();
}

class AnalysisDetailLoaded extends AnalysisState {
  final ResumeAnalysisModel analysis;

  const AnalysisDetailLoaded(this.analysis);

  @override
  List<Object?> get props => [analysis];
}

class AnalysisDetailError extends AnalysisState {
  final String message;

  const AnalysisDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
