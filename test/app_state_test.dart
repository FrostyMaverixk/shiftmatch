import 'package:flutter_test/flutter_test.dart';
import 'package:shiftmatch/data/mock_data.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/utils/geo.dart';

class _FakeLocationProvider extends LocationProvider {
  const _FakeLocationProvider(this.point);

  final GeoPoint? point;

  @override
  Future<GeoPoint?> currentLocation() async => point;
}

Gig _makeGig({
  required String id,
  String employerName = 'Employer',
  String role = 'Crew',
  int hourlyRate = 100,
  double distanceKm = 1.0,
  double latitude = 10.7,
  double longitude = 122.56,
  String address = 'Iloilo City',
  double rating = 4.5,
  int reviewCount = 10,
  bool isFlexibleHours = true,
  bool isVerified = true,
  List<ShiftSlot>? availableShifts,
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
    rating: rating,
    reviewCount: reviewCount,
    isFlexibleHours: isFlexibleHours,
    employmentType: 'Part-time',
    isVerified: isVerified,
    imageAsset: 'assets/images/cafe_horizon.jpg',
    about: 'About $employerName',
    requirements: const ['At least 18 years old'],
    availableShifts: availableShifts ??
        const [
          ShiftSlot(
            id: 'slot-1',
            dayShort: 'Tue',
            dayFull: 'Tuesday',
            startHour: 13,
            endHour: 17,
          ),
        ],
    ratingBreakdown: const RatingBreakdown(
      payPunctuality: 4.5,
      respectForHours: 4.5,
      workEnvironment: 4.5,
    ),
    reviews: const [],
  );
}

void main() {
  test('Pagination loads 10 per page and resets on filter toggle', () {
    final gigs = List<Gig>.generate(
      25,
      (i) => _makeGig(
        id: 'gig-$i',
        employerName: 'Employer $i',
        distanceKm: (i + 1).toDouble(),
      ),
    );
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      gigs: gigs,
      applications: const [],
    );

    expect(state.visibleGigs.length, 10);
    expect(state.hasMoreGigs, isTrue);

    state.loadMoreGigs();
    expect(state.visibleGigs.length, 20);
    expect(state.hasMoreGigs, isTrue);

    state.loadMoreGigs();
    expect(state.visibleGigs.length, 25);
    expect(state.hasMoreGigs, isFalse);

    state.toggleFlexibleHoursOnly();
    expect(state.visibleGigs.length, 10);
    expect(state.hasMoreGigs, isTrue);
  });

  test('Device location updates Nearby order and distance labels', () async {
    final gigA = _makeGig(
      id: 'gig-a',
      employerName: 'Gig A',
      distanceKm: 0.5,
      latitude: 14.6,
      longitude: 121.0,
    );
    final gigB = _makeGig(
      id: 'gig-b',
      employerName: 'Gig B',
      distanceKm: 5.0,
      latitude: 10.7,
      longitude: 122.56,
    );
    final state = AppState(
      locationProvider: const _FakeLocationProvider(GeoPoint(10.7, 122.56)),
      gigs: [gigA, gigB],
      applications: const [],
    );

    expect(state.filteredGigs.first.id, 'gig-a');

    await state.refreshLocation();

    expect(state.filteredGigs.first.id, 'gig-b');
    expect(state.distanceLabelFor(gigB), '0.0 km');
  });

  test('Default mock data with no location puts StudyHub Coworking first', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );

    expect(state.filteredGigs.first.id, 'studyhub-coworking');
  });

  test(
      'Highest rating sorts descending, verified first, and preserves tie order',
      () {
    final g1 = _makeGig(id: 'g1', rating: 4.5, isVerified: true);
    final g2 = _makeGig(id: 'g2', rating: 4.5, isVerified: true);
    final g3 = _makeGig(id: 'g3', rating: 4.9, isVerified: true);
    final g4 = _makeGig(id: 'g4', rating: 5.0, isVerified: false);

    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      gigs: [g1, g2, g3, g4],
      applications: const [],
    );
    state.toggleHighestRatingFilter();

    expect(
      state.filteredGigs.map((g) => g.id).toList(),
      ['g3', 'g1', 'g2', 'g4'],
    );
  });

  test('Multi-token search matches across fields', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );
    state.setSearchQuery('cafe iloilo');

    expect(
      state.filteredGigs.map((g) => g.id).toList(),
      ['cafe-horizon'],
    );
  });

  test('Conflict-free alternative shifts exclude class and application overlaps',
      () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );

    final alternatives =
        state.getConflictFreeAlternativeShifts('cafe-horizon');
    expect(alternatives.map((s) => s.id).toList(), ['ch-tue']);
  });

  test('applyToGig preserves or resets status and re-queues rejected apps', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      clock: () => DateTime(2026, 12, 7),
    );

    final greenmart = state.gigById('greenmart-grocery')!;
    final sameShift = greenmart.availableShifts[0]; // gm-sat
    final otherShift = greenmart.availableShifts[1]; // gm-sun

    state.applyToGig(greenmart, sameShift);
    expect(
      state.applicationForGig('greenmart-grocery')!.status,
      ApplicationStatus.accepted,
    );

    state.applyToGig(greenmart, otherShift);
    expect(
      state.applicationForGig('greenmart-grocery')!.status,
      ApplicationStatus.pending,
    );

    final rejectedShift = MockData.initialGigs[3].availableShifts[0];
    final rejectedApp = JobApplication(
      id: 'app-rejected',
      gigId: 'studyhub-coworking',
      employerName: 'StudyHub Coworking',
      role: 'Front Desk Student Crew',
      imageAsset: 'assets/images/studyhub_coworking.jpg',
      appliedDateLabel: 'Apr 1, 2025',
      status: ApplicationStatus.rejected,
      selectedShift: rejectedShift,
    );
    final stateWithRejected = AppState(
      locationProvider: const _FakeLocationProvider(null),
      applications: [...MockData.initialApplications, rejectedApp],
      clock: () => DateTime(2026, 12, 7),
    );
    final studyhub = stateWithRejected.gigById('studyhub-coworking')!;
    stateWithRejected.applyToGig(studyhub, studyhub.availableShifts[1]);

    final updated = stateWithRejected.applications.first;
    expect(updated.gigId, 'studyhub-coworking');
    expect(updated.status, ApplicationStatus.pending);
    expect(updated.appliedDateLabel, 'Dec 7, 2026');
  });

  test('postEmployerReview computes exact average and formats reviewer metadata',
      () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
      clock: () => DateTime(2026, 12, 7),
    );

    state.postEmployerReview('cafe-horizon', rating: 5, comment: '');

    final gig = state.gigById('cafe-horizon')!;
    expect(gig.rating, closeTo(152.2 / 33, 1e-9));
    expect(gig.reviewCount, 33);

    final latest = gig.reviews.first;
    expect(latest.reviewerName, 'Christian P.');
    expect(latest.avatarAsset, isNull);
    expect(latest.dateLabel, 'Dec 7, 2026');
    expect(latest.comment, '');
  });

  test('updateScheduleEntry ignores invalid endHour <= startHour', () {
    final state = AppState(
      locationProvider: const _FakeLocationProvider(null),
    );
    final before = state.schedule.firstWhere((e) => e.dayShort == 'Mon');

    state.updateScheduleEntry(
      dayShort: 'Mon',
      startHour: 12,
      endHour: 12,
      type: ScheduleSlotType.free,
    );
    state.updateScheduleEntry(
      dayShort: 'Mon',
      startHour: 14,
      endHour: 10,
      type: ScheduleSlotType.free,
    );

    final after = state.schedule.firstWhere((e) => e.dayShort == 'Mon');
    expect(after.startHour, before.startHour);
    expect(after.endHour, before.endHour);
    expect(after.type, before.type);
  });
}
