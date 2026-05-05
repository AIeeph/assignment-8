import 'dart:async';

import '../models/streamy_relationship_snapshot.dart';

class StreamyCloudSyncService {
  final StreamController<StreamyRelationshipSnapshot> _snapshotController =
      StreamController<StreamyRelationshipSnapshot>.broadcast();

  Stream<StreamyRelationshipSnapshot> get snapshots => _snapshotController.stream;

  // Chapter 16 uses cloud collections that update the UI reactively.
  // This app keeps the same boundary so it can later be replaced by Firestore.
  void publishSnapshot(StreamyRelationshipSnapshot snapshot) {
    if (!_snapshotController.isClosed) {
      _snapshotController.add(snapshot);
    }
  }

  void dispose() {
    _snapshotController.close();
  }
}
