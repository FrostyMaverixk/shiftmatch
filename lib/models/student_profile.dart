class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.firstName,
    required this.programAndSchool,
    required this.email,
    required this.phone,
    required this.bio,
    required this.hiredGigsCount,
    required this.avgRating,
  });

  final String fullName;
  final String firstName;
  final String programAndSchool;
  final String email;
  final String phone;
  final String bio;
  final int hiredGigsCount;
  final double avgRating;

  StudentProfile copyWith({
    String? fullName,
    String? firstName,
    String? programAndSchool,
    String? email,
    String? phone,
    String? bio,
  }) {
    return StudentProfile(
      fullName: fullName ?? this.fullName,
      firstName: firstName ?? this.firstName,
      programAndSchool: programAndSchool ?? this.programAndSchool,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      hiredGigsCount: hiredGigsCount,
      avgRating: avgRating,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
    );
  }
}
