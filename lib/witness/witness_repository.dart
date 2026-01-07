import 'package:cloud_firestore/cloud_firestore.dart';

class WitnessRepository {
  final FirebaseFirestore _firestore;

  WitnessRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> publishLog({
    required String commitment,
    required bool isSuccess,
    required int durationMinutes,
  }) async {
    try {
      await _firestore.collection('witness_feed').add({
        'commitment': commitment,
        'status': isSuccess ? 'HONORED' : 'FORFEITED',
        'duration_minutes': durationMinutes,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Fail silently. The witness observes, it does not complain.
      print("Witness log failed: $e");
    }
  }

  Stream<QuerySnapshot> getWitnessFeed() {
    return _firestore
        .collection('witness_feed')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }
}
