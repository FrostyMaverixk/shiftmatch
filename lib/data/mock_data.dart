import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/models/student_profile.dart';

class MockData {
  MockData._();

  static const StudentProfile initialProfile = StudentProfile(
    fullName: 'Christian Paul',
    firstName: 'Christian',
    programAndSchool: 'BSIT Student \u2022 WVSU',
    email: 'christian.paul@wvsu.edu.ph',
    phone: '+63 917 482 1034',
    bio:
        '3rd-year BS Information Technology student looking for flexible part-time shifts around morning classes.',
    hiredGigsCount: 2,
    avgRating: 4.6,
  );

  static const List<ScheduleEntry> initialSchedule = [
    ScheduleEntry(
      dayShort: 'Mon',
      dayFull: 'Monday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Tue',
      dayFull: 'Tuesday',
      startHour: 13,
      endHour: 17,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Wed',
      dayFull: 'Wednesday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Thu',
      dayFull: 'Thursday',
      startHour: 13,
      endHour: 17,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Fri',
      dayFull: 'Friday',
      startHour: 8,
      endHour: 12,
      type: ScheduleSlotType.classSlot,
    ),
    ScheduleEntry(
      dayShort: 'Sat',
      dayFull: 'Saturday',
      startHour: 10,
      endHour: 16,
      type: ScheduleSlotType.free,
    ),
    ScheduleEntry(
      dayShort: 'Sun',
      dayFull: 'Sunday',
      startHour: 10,
      endHour: 16,
      type: ScheduleSlotType.free,
    ),
  ];

  static const List<Gig> initialGigs = [
    Gig(
      id: 'cafe-horizon',
      employerName: 'Cafe Horizon',
      role: 'Barista / Crew',
      hourlyRate: 120,
      distanceKm: 1.2,
      latitude: 10.6965,
      longitude: 122.5645,
      address: '123 Mabini St., Iloilo City',
      rating: 4.6,
      reviewCount: 32,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/cafe_horizon.jpg',
      about:
          'Assist in daily operations, prepare beverages, serve customers, and maintain a clean workspace.',
      requirements: [
        'At least 18 years old',
        'With or without experience',
        'Willing to work on weekends (optional)',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'ch-wed',
          dayShort: 'Wed',
          dayFull: 'Wednesday',
          startHour: 9,
          endHour: 13,
        ),
        ShiftSlot(
          id: 'ch-tue',
          dayShort: 'Tue',
          dayFull: 'Tuesday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'ch-thu',
          dayShort: 'Thu',
          dayFull: 'Thursday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'ch-sat',
          dayShort: 'Sat',
          dayFull: 'Saturday',
          startHour: 10,
          endHour: 16,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 4.5,
        respectForHours: 4.6,
        workEnvironment: 4.4,
      ),
      reviews: [
        EmployerReview(
          id: 'rev-1',
          reviewerName: 'Maria S.',
          avatarAsset: 'assets/images/avatar_maria.jpg',
          dateLabel: 'Apr 12, 2025',
          rating: 5,
          comment: 'Very organized and kind. Always pays on time!',
        ),
        EmployerReview(
          id: 'rev-2',
          reviewerName: 'James T.',
          avatarAsset: 'assets/images/avatar_james.jpg',
          dateLabel: 'Mar 5, 2025',
          rating: 5,
          comment: 'Good work environment. Managers are approachable.',
        ),
        EmployerReview(
          id: 'rev-3',
          reviewerName: 'Ella D.',
          avatarAsset: 'assets/images/avatar_ella.jpg',
          dateLabel: 'Feb 18, 2025',
          rating: 5,
          comment: 'Flexible schedule and fair treatment for students.',
        ),
      ],
    ),
    Gig(
      id: 'techzone-ph',
      employerName: 'TechZone PH',
      role: 'Campus Assistant',
      hourlyRate: 100,
      distanceKm: 2.4,
      latitude: 10.7140,
      longitude: 122.5460,
      address: '2F Cyberzone, Mandurriao, Iloilo City',
      rating: 4.3,
      reviewCount: 18,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/techzone_ph.jpg',
      about:
          'Support student tech inquiries, organize demo units, assist with basic laptop setup, and log daily inventory.',
      requirements: [
        'Currently enrolled college student',
        'Basic familiarity with laptops and peripherals',
        'Friendly and patient customer communication',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'tz-thu',
          dayShort: 'Thu',
          dayFull: 'Thursday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'tz-sat',
          dayShort: 'Sat',
          dayFull: 'Saturday',
          startHour: 11,
          endHour: 15,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 4.4,
        respectForHours: 4.3,
        workEnvironment: 4.2,
      ),
      reviews: [
        EmployerReview(
          id: 'rev-tz-1',
          reviewerName: 'James T.',
          avatarAsset: 'assets/images/avatar_james.jpg',
          dateLabel: 'Apr 4, 2025',
          rating: 4,
          comment: 'Great for IT students. Supervisors respect exam weeks.',
        ),
      ],
    ),
    Gig(
      id: 'greenmart-grocery',
      employerName: 'GreenMart Grocery',
      role: 'Sales Associate',
      hourlyRate: 110,
      distanceKm: 1.8,
      latitude: 10.6985,
      longitude: 122.5615,
      address: '45 General Luna St., Iloilo City',
      rating: 4.8,
      reviewCount: 27,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/greenmart_grocery.jpg',
      about:
          'Help shoppers locate items, restock fresh produce shelves, and assist with quick checkout bagging during peak hours.',
      requirements: [
        'At least 18 years old',
        'Detail-oriented and reliable',
        'Available for afternoon or weekend shifts',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'gm-sat',
          dayShort: 'Sat',
          dayFull: 'Saturday',
          startHour: 10,
          endHour: 16,
        ),
        ShiftSlot(
          id: 'gm-sun',
          dayShort: 'Sun',
          dayFull: 'Sunday',
          startHour: 10,
          endHour: 15,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 4.9,
        respectForHours: 4.8,
        workEnvironment: 4.7,
      ),
      reviews: [
        EmployerReview(
          id: 'rev-gm-1',
          reviewerName: 'Ella D.',
          avatarAsset: 'assets/images/avatar_ella.jpg',
          dateLabel: 'Apr 9, 2025',
          rating: 5,
          comment: 'Super supportive team and prompt weekly payouts.',
        ),
      ],
    ),
    Gig(
      id: 'studyhub-coworking',
      employerName: 'StudyHub Coworking',
      role: 'Front Desk Student Crew',
      hourlyRate: 105,
      distanceKm: 0.9,
      latitude: 10.7075,
      longitude: 122.5690,
      address: '18 Luna St., La Paz, Iloilo City',
      rating: 4.7,
      reviewCount: 15,
      isFlexibleHours: true,
      employmentType: 'Part-time',
      isVerified: true,
      imageAsset: 'assets/images/studyhub_coworking.jpg',
      about:
          'Check in study pass guests, manage quiet room reservations, and keep the coffee bar stocked between classes.',
      requirements: [
        'Currently enrolled student',
        'Comfortable using digital booking sheets',
        'Quiet, welcoming presence',
      ],
      availableShifts: [
        ShiftSlot(
          id: 'sh-tue',
          dayShort: 'Tue',
          dayFull: 'Tuesday',
          startHour: 13,
          endHour: 17,
        ),
        ShiftSlot(
          id: 'sh-sun',
          dayShort: 'Sun',
          dayFull: 'Sunday',
          startHour: 11,
          endHour: 15,
        ),
      ],
      ratingBreakdown: RatingBreakdown(
        payPunctuality: 4.7,
        respectForHours: 4.8,
        workEnvironment: 4.6,
      ),
      reviews: [
        EmployerReview(
          id: 'rev-sh-1',
          reviewerName: 'Maria S.',
          avatarAsset: 'assets/images/avatar_maria.jpg',
          dateLabel: 'Mar 28, 2025',
          rating: 5,
          comment: 'Quiet workspace where you can even study on slow breaks.',
        ),
      ],
    ),
  ];

  static final List<JobApplication> initialApplications = [
    JobApplication(
      id: 'app-1',
      gigId: 'cafe-horizon',
      employerName: 'Cafe Horizon',
      role: 'Barista / Crew',
      imageAsset: 'assets/images/cafe_horizon.jpg',
      appliedDateLabel: 'Apr 25, 2025',
      status: ApplicationStatus.pending,
      selectedShift: initialGigs[0].availableShifts[0],
    ),
    JobApplication(
      id: 'app-2',
      gigId: 'techzone-ph',
      employerName: 'TechZone PH',
      role: 'Campus Assistant',
      imageAsset: 'assets/images/techzone_ph.jpg',
      appliedDateLabel: 'Apr 22, 2025',
      status: ApplicationStatus.pending,
      selectedShift: initialGigs[1].availableShifts[0],
    ),
    JobApplication(
      id: 'app-3',
      gigId: 'greenmart-grocery',
      employerName: 'GreenMart Grocery',
      role: 'Sales Associate',
      imageAsset: 'assets/images/greenmart_grocery.jpg',
      appliedDateLabel: 'Apr 20, 2025',
      status: ApplicationStatus.accepted,
      selectedShift: initialGigs[2].availableShifts[0],
    ),
  ];

  static const List<AppNotification> initialNotifications = [
    AppNotification(
      id: 'notif-1',
      title: 'Schedule Conflict Detected',
      body:
          'Cafe Horizon (Wed 9:00 AM \u2013 1:00 PM) overlaps with your Wednesday 8:00 AM \u2013 12:00 PM class.',
      timeAgo: '10m ago',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-2',
      title: 'Application Accepted!',
      body:
          'GreenMart Grocery confirmed your Saturday Sales Associate shift.',
      timeAgo: '2d ago',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-3',
      title: 'New Nearby Gig Match',
      body: 'StudyHub Coworking (0.9 km away) matches your Tuesday free slot.',
      timeAgo: '3d ago',
      isRead: true,
    ),
  ];
}
