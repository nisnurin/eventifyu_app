import 'dart:math';

import '../constants/app_constants.dart';

/// What is stored inside a student's attendance QR code:
///   `eventifyu:v1:<eventId>:<userId>:<secretToken>`
///
/// The secret token is generated when the student registers and stored in the
/// registration document. The organizer app re-checks it, so a QR cannot be
/// forged just by knowing someone's user ID (anti-proxy attendance).
class QrPayload {
  const QrPayload({
    required this.eventId,
    required this.userId,
    required this.token,
  });

  final String eventId;
  final String userId;
  final String token;

  String encode() => '${AppConfig.qrPrefix}:$eventId:$userId:$token';

  static QrPayload? parse(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(':');
    // prefix has 2 parts ("eventifyu", "v1") + eventId + userId + token
    if (parts.length != 5 || '${parts[0]}:${parts[1]}' != AppConfig.qrPrefix) {
      return null;
    }
    return QrPayload(eventId: parts[2], userId: parts[3], token: parts[4]);
  }

  static String newToken([int length = 16]) {
    const chars = 'abcdefghijkmnpqrstuvwxyz23456789';
    final rnd = Random.secure();
    return List.generate(length, (_) => chars[rnd.nextInt(chars.length)])
        .join();
  }
}
