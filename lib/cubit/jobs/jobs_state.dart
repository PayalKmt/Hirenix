import 'package:equatable/equatable.dart';
import 'package:hirenix/model/response/job_model.dart';

abstract class JobsState extends Equatable {
  const JobsState();

  @override
  List<Object?> get props => [];
}

class JobsInitial extends JobsState {
  const JobsInitial();
}

class JobsLoading extends JobsState {
  const JobsLoading();
}

class JobsLoaded extends JobsState {
  final List<JobModel> jobs;
  final List<String> detectedRoles;
  final String analysisId;

  const JobsLoaded({
    required this.jobs,
    required this.detectedRoles,
    required this.analysisId,
  });

  @override
  List<Object?> get props => [jobs, detectedRoles, analysisId];
}

class JobsError extends JobsState {
  final String message;

  const JobsError(this.message);

  @override
  List<Object?> get props => [message];
}
