import 'package:equatable/equatable.dart';
import 'package:hirenix/model/response/resume_analysis_model.dart';

abstract class UploadState extends Equatable {
  const UploadState();

  @override
  List<Object?> get props => [];
}

class UploadInitial extends UploadState {
  const UploadInitial();
}

class UploadInProgress extends UploadState {
  final double progress;

  const UploadInProgress(this.progress);

  @override
  List<Object?> get props => [progress];
}

class UploadAnalyzing extends UploadState {
  final String analysisId;

  const UploadAnalyzing(this.analysisId);

  @override
  List<Object?> get props => [analysisId];
}

class UploadCompleted extends UploadState {
  final ResumeAnalysisModel analysis;

  const UploadCompleted(this.analysis);

  @override
  List<Object?> get props => [analysis];
}

class UploadFailed extends UploadState {
  final String message;
  final String? fileId;

  const UploadFailed(this.message, {this.fileId});

  @override
  List<Object?> get props => [message, fileId];
}
