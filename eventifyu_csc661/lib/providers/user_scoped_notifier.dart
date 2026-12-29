import 'package:flutter/foundation.dart';

/// Base class for providers whose data belongs to the signed-in user
/// (events stream, registrations stream).
///
/// DRY: the "restart my stream when the user changes / stop on sign-out"
/// logic was needed by several providers, so it is written once here.
///
/// Note: [onUserChanged] must NOT call notifyListeners() synchronously because
/// it runs while the widget tree is building (ProxyProvider.update). The
/// stream callbacks notify later, which is safe.
abstract class UserScopedNotifier extends ChangeNotifier {
  String? _uid;

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    onUserChanged(uid);
  }

  @protected
  void onUserChanged(String? uid);
}
