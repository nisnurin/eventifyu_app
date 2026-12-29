import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/event_model.dart';

/// All reads/writes of events/{eventId}.
class EventService {
  EventService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection(FirestorePaths.events);

  /// One live stream for the whole app. Campus scale (hundreds of events), so
  /// filtering / searching happens on the phone instead of many Firestore
  /// queries and composite indexes.
  Stream<List<EventModel>> watchAll() =>
      _events.orderBy('startTime').snapshots().map(
            (snap) => snap.docs.map(EventModel.fromDoc).toList(),
          );

  Future<void> create(EventModel event) =>
      _events.add(event.toMap()).then((_) {});

  /// Updates only editable fields so counters are never overwritten.
  Future<void> update(EventModel event) => _events.doc(event.id).update({
        'title': event.title,
        'description': event.description,
        'category': event.category,
        'tags': event.tags,
        'venueName': event.venueName,
        'latitude': event.latitude,
        'longitude': event.longitude,
        'startTime': Timestamp.fromDate(event.startTime),
        'endTime': Timestamp.fromDate(event.endTime),
        'capacity': event.capacity,
        'imageUrl': event.imageUrl,
      });

  Future<void> delete(String eventId) => _events.doc(eventId).delete();
}
