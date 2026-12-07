import 'package:shiftmatch/models/gig.dart';

enum ApplicationStatus {
  pending,
  accepted,
  rejected,
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.gigId,
    required this.employerName,
    required this.role,
    required this.imageAsset,
    required this.appliedDateLabel,
    required this.status,
    required this.selectedShift,
  });

  final String id;
  final String gigId;
  final String employerName;
  final String role;
  final String imageAsset;
  final String appliedDateLabel;
  final ApplicationStatus status;
  final ShiftSlot selectedShift;

  JobApplication copyWith({
    ApplicationStatus? status,
    ShiftSlot? selectedShift,
    String? appliedDateLabel,
  }) {
    return JobApplication(
      id: id,
      gigId: gigId,
      employerName: employerName,
      role: role,
      imageAsset: imageAsset,
      appliedDateLabel: appliedDateLabel ?? this.appliedDateLabel,
      status: status ?? this.status,
      selectedShift: selectedShift ?? this.selectedShift,
    );
  }
}
