import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shiftmatch/data/mock_data.dart';
import 'package:shiftmatch/models/application.dart';
import 'package:shiftmatch/models/gig.dart';
import 'package:shiftmatch/models/schedule_entry.dart';
import 'package:shiftmatch/models/student_profile.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/utils/date_format.dart';
import 'package:shiftmatch/utils/geo.dart';
import 'package:shiftmatch/utils/paginator.dart';

class AppState extends ChangeNotifier {
  AppState({
    LocationProvider locationProvider = const DeviceLocationProvider(),
    StudentProfile? profile,
    List<ScheduleEntry>? schedule,
    List<Gig>? gigs,
    List<JobApplication>? applications,
    List<AppNotification>? notifications,
    DateTime Function()? clock,
  })  : _locationProvider = locationProvider,
        _profile = profile ?? MockData.initialProfile,
        _schedule = List<ScheduleEntry>.from(
          schedule ?? MockData.initialSchedule,
        ),
        _gigs = List<Gig>.from(gigs ?? MockData.initialGigs),
        _applications = List<JobApplication>.from(
          applications ?? MockData.initialApplications,
        ),
        _notifications = List<AppNotification>.from(
          notifications ?? MockData.initialNotifications,
        ),
        _clock = clock ?? DateTime.now;

  static const int gigsPageSize = 10;

  final LocationProvider _locationProvider;
  final DateTime Function() _clock;
  final Paginator _gigPaginator = Paginator(pageSize: gigsPageSize);

  int _currentTabIndex = 0;
  String _searchQuery = '';
  bool _nearbyFilter = true;
  bool _flexibleHoursOnly = false;
  bool _highestRatingFilter = false;

  GeoPoint? _userLocation;
  bool _isLocating = false;
  bool _disposed = false;
  List<Gig>? _filteredGigsCache;

  StudentProfile _profile;
  final List<ScheduleEntry> _schedule;
  final List<Gig> _gigs;
  final List<JobApplication> _applications;
  final List<AppNotification> _notifications;
  final Set<String> _bookmarkedGigIds = <String>{};

  bool _conflictAlertsEnabled = true;
  bool _pushNotificationsEnabled = true;
  bool _verifiedOnlyDefault = true;

  int get currentTabIndex => _currentTabIndex;
  String get searchQuery => _searchQuery;
  bool get nearbyFilter => _nearbyFilter;
  bool get flexibleHoursOnly => _flexibleHoursOnly;
  bool get highestRatingFilter => _highestRatingFilter;
  GeoPoint? get userLocation => _userLocation;

  StudentProfile get profile => _profile;
  List<ScheduleEntry> get schedule => List.unmodifiable(_schedule);
  List<Gig> get gigs => List.unmodifiable(_gigs);
  List<JobApplication> get applications => List.unmodifiable(_applications);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  bool get conflictAlertsEnabled => _conflictAlertsEnabled;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get verifiedOnlyDefault => _verifiedOnlyDefault;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  @override
  void notifyListeners() {
    _filteredGigsCache = null;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> refreshLocation() async {
    if (_isLocating) return;
    _isLocating = true;
    GeoPoint? point;
    try {
      point = await _locationProvider.currentLocation();
    } finally {
      _isLocating = false;
    }
    if (_disposed) return;
    if (point != null) {
      _userLocation = point;
      notifyListeners();
    }
  }

  double distanceKmTo(Gig gig) {
    final location = _userLocation;
    if (location == null) return gig.distanceKm;
    return distanceKmBetween(
      location,
      GeoPoint(gig.latitude, gig.longitude),
    );
  }

  String distanceLabelFor(Gig gig) => formatDistanceKm(distanceKmTo(gig));

  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleNearbyFilter() {
    _nearbyFilter = !_nearbyFilter;
    if (_nearbyFilter) {
      _highestRatingFilter = false;
      if (_userLocation == null) {
        unawaited(refreshLocation());
      }
    }
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleFlexibleHoursOnly() {
    _flexibleHoursOnly = !_flexibleHoursOnly;
    _gigPaginator.reset();
    notifyListeners();
  }

  void toggleHighestRatingFilter() {
    _highestRatingFilter = !_highestRatingFilter;
    if (_highestRatingFilter) {
      _nearbyFilter = false;
    }
    _gigPaginator.reset();
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _nearbyFilter = true;
    _flexibleHoursOnly = false;
    _highestRatingFilter = false;
    _gigPaginator.reset();
    notifyListeners();
  }

  List<Gig> get filteredGigs =>
      _filteredGigsCache ??= List.unmodifiable(_computeFilteredGigs());

  List<Gig> get visibleGigs =>
      List.unmodifiable(_gigPaginator.page(filteredGigs));

  bool get hasMoreGigs => _gigPaginator.hasMore(filteredGigs.length);

  void loadMoreGigs() {
    if (_gigPaginator.loadMore(filteredGigs.length)) {
      notifyListeners();
    }
  }

  List<Gig> _computeFilteredGigs() {
    final tokens = _searchQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final results = _gigs.where((gig) {
      if (_flexibleHoursOnly && !gig.isFlexibleHours) return false;
      if (tokens.isEmpty) return true;
      final employer = gig.employerName.toLowerCase();
      final role = gig.role.toLowerCase();
      final address = gig.address.toLowerCase();
      return tokens.every(
        (token) =>
            employer.contains(token) ||
            role.contains(token) ||
            address.contains(token),
      );
    }).toList();

    final originalIndex = <String, int>{};
    final distances = <String, double>{};
    for (var i = 0; i < results.length; i++) {
      final gig = results[i];
      originalIndex[gig.id] = i;
      distances[gig.id] = distanceKmTo(gig);
    }

    results.sort((a, b) {
      if (_verifiedOnlyDefault && a.isVerified != b.isVerified) {
        return a.isVerified ? -1 : 1;
      }
      if (_highestRatingFilter) {
        final ratingCmp = b.rating.compareTo(a.rating);
        if (ratingCmp != 0) return ratingCmp;
      } else if (_nearbyFilter) {
        final distCmp = distances[a.id]!.compareTo(distances[b.id]!);
        if (distCmp != 0) return distCmp;
      }
      return originalIndex[a.id]!.compareTo(originalIndex[b.id]!);
    });

    return results;
  }

  Gig? gigById(String id) {
    for (final gig in _gigs) {
      if (gig.id == id) return gig;
    }
    return null;
  }

  bool isBookmarked(String gigId) => _bookmarkedGigIds.contains(gigId);

  void toggleBookmark(String gigId) {
    if (_bookmarkedGigIds.contains(gigId)) {
      _bookmarkedGigIds.remove(gigId);
    } else {
      _bookmarkedGigIds.add(gigId);
    }
    notifyListeners();
  }

  JobApplication? applicationForGig(String gigId) {
    for (final app in _applications) {
      if (app.gigId == gigId) return app;
    }
    return null;
  }

  List<JobApplication> applicationsByStatus(ApplicationStatus status) {
    return _applications.where((a) => a.status == status).toList();
  }

  ScheduleEntry? findConflictForShift(ShiftSlot shift) {
    for (final entry in _schedule) {
      if (entry.type == ScheduleSlotType.classSlot &&
          entry.dayShort == shift.dayShort &&
          hoursOverlap(
            shift.startHour,
            shift.endHour,
            entry.startHour,
            entry.endHour,
          )) {
        return entry;
      }
    }
    return null;
  }

  JobApplication? findApplicationOverlap(
    ShiftSlot shift, {
    required String excludeGigId,
  }) {
    for (final app in _applications) {
      if (app.status == ApplicationStatus.rejected) continue;
      if (app.gigId == excludeGigId) continue;
      if (app.selectedShift.dayShort == shift.dayShort &&
          hoursOverlap(
            shift.startHour,
            shift.endHour,
            app.selectedShift.startHour,
            app.selectedShift.endHour,
          )) {
        return app;
      }
    }
    return null;
  }

  List<ScheduleConflict> get conflicts {
    if (!_conflictAlertsEnabled) return const [];
    final list = <ScheduleConflict>[];
    for (final app in _applications) {
      if (app.status == ApplicationStatus.rejected) continue;
      final classOverlap = findConflictForShift(app.selectedShift);
      if (classOverlap != null) {
        list.add(
          ScheduleConflict(
            applicationId: app.id,
            gigId: app.gigId,
            gigName: app.employerName,
            role: app.role,
            dayFull: classOverlap.dayFull,
            classTimeRange: classOverlap.timeRange,
            shiftTimeRange: app.selectedShift.timeRange,
            conflictingShift: app.selectedShift,
          ),
        );
      }
    }
    return list;
  }

  List<ShiftSlot> getConflictFreeAlternativeShifts(String gigId) {
    final gig = gigById(gigId);
    if (gig == null) return const [];
    return gig.availableShifts
        .where(
          (shift) =>
              findConflictForShift(shift) == null &&
              findApplicationOverlap(shift, excludeGigId: gigId) == null,
        )
        .toList();
  }

  void switchApplicationShift(String applicationId, ShiftSlot newShift) {
    final index = _applications.indexWhere((a) => a.id == applicationId);
    if (index == -1) return;
    if (_applications[index].selectedShift.id == newShift.id) return;
    _applications[index] = _applications[index].copyWith(
      selectedShift: newShift,
      status: ApplicationStatus.pending,
    );
    notifyListeners();
  }

  void applyToGig(Gig gig, ShiftSlot shift) {
    final existingIndex = _applications.indexWhere((a) => a.gigId == gig.id);
    if (existingIndex == -1) {
      final now = _clock();
      _applications.insert(
        0,
        JobApplication(
          id: 'app-${now.microsecondsSinceEpoch}',
          gigId: gig.id,
          employerName: gig.employerName,
          role: gig.role,
          imageAsset: gig.imageAsset,
          appliedDateLabel: formatDateLabel(now),
          status: ApplicationStatus.pending,
          selectedShift: shift,
        ),
      );
    } else if (_applications[existingIndex].status ==
        ApplicationStatus.rejected) {
      final existing = _applications.removeAt(existingIndex);
      _applications.insert(
        0,
        existing.copyWith(
          selectedShift: shift,
          status: ApplicationStatus.pending,
          appliedDateLabel: formatDateLabel(_clock()),
        ),
      );
    } else if (_applications[existingIndex].selectedShift.id == shift.id) {
      return;
    } else {
      _applications[existingIndex] = _applications[existingIndex].copyWith(
        selectedShift: shift,
        status: ApplicationStatus.pending,
      );
    }
    notifyListeners();
  }

  void withdrawApplication(String applicationId) {
    _applications.removeWhere((a) => a.id == applicationId);
    notifyListeners();
  }

  void updateScheduleEntry({
    required String dayShort,
    required int startHour,
    required int endHour,
    required ScheduleSlotType type,
  }) {
    if (endHour <= startHour) return;
    final index = _schedule.indexWhere((e) => e.dayShort == dayShort);
    if (index == -1) return;
    _schedule[index] = _schedule[index].copyWith(
      startHour: startHour,
      endHour: endHour,
      type: type,
    );
    notifyListeners();
  }

  void addEmployerReview(String gigId, EmployerReview review) {
    final index = _gigs.indexWhere((g) => g.id == gigId);
    if (index == -1) return;
    final current = _gigs[index];
    final updatedReviews = [review, ...current.reviews];
    final newCount = current.reviewCount + 1;
    final newAvg =
        ((current.rating * current.reviewCount) + review.rating) / newCount;
    _gigs[index] = current.copyWith(
      reviews: updatedReviews,
      reviewCount: newCount,
      rating: newAvg,
    );
    notifyListeners();
  }

  void postEmployerReview(
    String gigId, {
    required int rating,
    required String comment,
  }) {
    final now = _clock();
    final parts = _profile.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final reviewerName = parts.length >= 2
        ? '${parts.first} ${parts.last[0].toUpperCase()}.'
        : (parts.isNotEmpty ? parts.first : _profile.firstName);

    addEmployerReview(
      gigId,
      EmployerReview(
        id: 'rev-${now.microsecondsSinceEpoch}',
        reviewerName: reviewerName,
        avatarAsset: null,
        dateLabel: formatDateLabel(now),
        rating: rating.clamp(1, 5),
        comment: comment.trim(),
      ),
    );
  }

  void updateProfile({
    required String fullName,
    required String programAndSchool,
    required String email,
    required String phone,
    required String bio,
  }) {
    final trimmedName = fullName.trim();
    final nameParts = trimmedName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final firstName =
        nameParts.isEmpty ? _profile.firstName : nameParts.first;
    final trimmedProgram = programAndSchool.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();

    _profile = _profile.copyWith(
      fullName: trimmedName.isEmpty ? _profile.fullName : trimmedName,
      firstName: firstName,
      programAndSchool:
          trimmedProgram.isEmpty ? _profile.programAndSchool : trimmedProgram,
      email: trimmedEmail.isEmpty ? _profile.email : trimmedEmail,
      phone: trimmedPhone.isEmpty ? _profile.phone : trimmedPhone,
      bio: bio.trim(),
    );
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void setConflictAlertsEnabled(bool value) {
    _conflictAlertsEnabled = value;
    notifyListeners();
  }

  void setPushNotificationsEnabled(bool value) {
    _pushNotificationsEnabled = value;
    notifyListeners();
  }

  void setVerifiedOnlyDefault(bool value) {
    if (_verifiedOnlyDefault == value) return;
    _verifiedOnlyDefault = value;
    _gigPaginator.reset();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
