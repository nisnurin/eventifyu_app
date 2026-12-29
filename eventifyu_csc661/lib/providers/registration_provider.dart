import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../models/event_model.dart';
import '../models/registration.dart';
import '../services/certificate_service.dart';
import '../services/notification_service.dart';
import '../services/registration_service.dart';
import 'user_scoped_notifier.dart';

/// "Registration status" state (CSC661 Provider requirement).
/// Holds the signed-in student's registrations and exposes register / cancel /
/// certificate actions.
class RegistrationProvider extends UserScopedNotifier {
  RegistrationProvider({
    required RegistrationService service,
    required NotificationService notifications,
    required CertificateService certificates,
  })  : _service = service,
        _notifications = notifications,
        _certificates = certificates;

  final RegistrationService _service;
  final NotificationService _notifications;
  final CertificateService _certificates;
  StreamSubscription<List<Registration>>? _sub;

  List<Registration> _all = const [];
  bool _loading = true;
  bool _busy = false;
  Object? _error;

  List<Registration> get all => _all;
  bool get isLoading => _loading;
  bool get isBusy => _busy;
  Object? get error => _error;

  /// Registration (any status) for an event, or null if never registered.
  Registration? forEvent(String eventId) {
    for (final r in _all) {
      if (r.eventId == eventId) return r;
    }
    return null;
  }

  /// Registered / waiting / attended events that have not finished yet.
  List<Registration> get upcoming {
    final now = DateTime.now();
    return _all
        .where((r) => r.status != RegistrationStatus.cancelled && !r.isPast(now))
        .toList()
      ..sort((a, b) => a.eventStart.compareTo(b.eventStart));
  }

  /// Finished events (newest first).
  List<Registration> get past {
    final now = DateTime.now();
    return _all
        .where((r) => r.status != RegistrationStatus.cancelled && r.isPast(now))
        .toList()
      ..sort((a, b) => b.eventStart.compareTo(a.eventStart));
  }

  List<Registration> get certificates =>
      _all.where((r) => r.certificateReady).toList();

  // Actions

  /// Returns the resulting status (registered or waitlisted).
  Future<RegistrationStatus> register(EventModel event, AppUser user) async {
    // Validation gate (kept from CSC660): complete profile first.
    if (!user.hasRegistrationDetails) {
      throw const AppException(
          'Please complete your profile (name, student ID, phone, faculty) before registering.');
    }
    return _guard(() async {
      final status = await _service.register(event, user);
      if (status == RegistrationStatus.registered) {
        // A failed reminder must never undo a successful registration.
        try {
          await _notifications.scheduleReminder(event);
        } catch (e) {
          debugPrint('Reminder not scheduled: $e');
        }
      }
      return status;
    });
  }

  Future<void> cancel(Registration reg) => _guard(() async {
        await _service.cancel(reg);
        try {
          await _notifications.cancelReminder(reg.eventId);
        } catch (e) {
          debugPrint('Reminder not cancelled: $e');
        }
      });

  Future<void> downloadCertificate(Registration reg) =>
      _guard(() => _certificates.download(reg));

  Future<T> _guard<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    _sub = null;
    _all = const [];
    _error = null;
    _loading = uid != null;
    if (uid == null) return;

    _sub = _service.watchForUser(uid).listen(
      (regs) {
        _all = regs;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e;
        _loading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
