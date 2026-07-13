class JobModel {
  final String jobId;
  final String title;
  final String company;
  final String? companyLogo;
  final String? employmentType;
  final String? location;
  final bool isRemote;
  final String? salary;
  final String? description;
  final String? applyLink;
  final String matchedRole;

  const JobModel({
    required this.jobId,
    required this.title,
    required this.company,
    this.companyLogo,
    this.employmentType,
    this.location,
    this.isRemote = false,
    this.salary,
    this.description,
    this.applyLink,
    this.matchedRole = '',
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      jobId: json['jobId']?.toString() ?? '',
      title: json['title'] ?? 'Untitled Role',
      company: json['company'] ?? 'Unknown Company',
      companyLogo: json['companyLogo'],
      employmentType: json['employmentType'],
      location: json['location'],
      isRemote: json['isRemote'] ?? false,
      salary: json['salary'],
      description: json['description'],
      applyLink: json['applyLink'],
      matchedRole: json['matchedRole'] ?? '',
    );
  }
}
