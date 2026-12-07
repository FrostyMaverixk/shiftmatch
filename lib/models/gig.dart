String formatClockHour(int hour) {
  final normalized = hour % 24;
  if (normalized == 0) return '12:00 AM';
  if (normalized == 12) return '12:00 PM';
  if (normalized < 12) return '$normalized:00 AM';
  return '${normalized - 12}:00 PM';
}

bool hoursOverlap(int aStart, int aEnd, int bStart, int bEnd) =>
    aStart < bEnd && aEnd > bStart;

class ShiftSlot {
  const ShiftSlot({
    required this.id,
    required this.dayShort,
    required this.dayFull,
    required this.startHour,
    required this.endHour,
  });

  final String id;
  final String dayShort;
  final String dayFull;
  final int startHour;
  final int endHour;

  String get timeRange =>
      '${formatClockHour(startHour)} \u2013 ${formatClockHour(endHour)}';

  String get fullLabel => '$dayFull, $timeRange';

  String get compactLabel => '$dayShort \u2022 $timeRange';
}

class RatingBreakdown {
  const RatingBreakdown({
    required this.payPunctuality,
    required this.respectForHours,
    required this.workEnvironment,
  });

  final double payPunctuality;
  final double respectForHours;
  final double workEnvironment;
}

class EmployerReview {
  const EmployerReview({
    required this.id,
    required this.reviewerName,
    this.avatarAsset,
    required this.dateLabel,
    required this.rating,
    required this.comment,
  });

  final String id;
  final String reviewerName;
  final String? avatarAsset;
  final String dateLabel;
  final int rating;
  final String comment;
}

class Gig {
  const Gig({
    required this.id,
    required this.employerName,
    required this.role,
    required this.hourlyRate,
    required this.distanceKm,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.isFlexibleHours,
    required this.employmentType,
    required this.isVerified,
    required this.imageAsset,
    required this.about,
    required this.requirements,
    required this.availableShifts,
    required this.ratingBreakdown,
    required this.reviews,
  });

  final String id;
  final String employerName;
  final String role;
  final int hourlyRate;
  /// Fallback distance from campus in km, used when device location is unavailable.
  final double distanceKm;
  final double latitude;
  final double longitude;
  final String address;
  final double rating;
  final int reviewCount;
  final bool isFlexibleHours;
  final String employmentType;
  final bool isVerified;
  final String imageAsset;
  final String about;
  final List<String> requirements;
  final List<ShiftSlot> availableShifts;
  final RatingBreakdown ratingBreakdown;
  final List<EmployerReview> reviews;

  String get rateLabel => '\u20B1$hourlyRate/hour';

  Gig copyWith({
    double? rating,
    int? reviewCount,
    List<EmployerReview>? reviews,
  }) {
    return Gig(
      id: id,
      employerName: employerName,
      role: role,
      hourlyRate: hourlyRate,
      distanceKm: distanceKm,
      latitude: latitude,
      longitude: longitude,
      address: address,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFlexibleHours: isFlexibleHours,
      employmentType: employmentType,
      isVerified: isVerified,
      imageAsset: imageAsset,
      about: about,
      requirements: requirements,
      availableShifts: availableShifts,
      ratingBreakdown: ratingBreakdown,
      reviews: reviews ?? this.reviews,
    );
  }
}
