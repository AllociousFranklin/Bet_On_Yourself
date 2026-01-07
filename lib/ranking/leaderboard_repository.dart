import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create or Update User Profile
  Future<void> createUserProfile(User user, {String? name}) async {
    await _firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'displayName':
          name ?? user.displayName ?? 'User ${user.uid.substring(0, 4)}',
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Also init leaderboard entry
    await saveScore(
        0); // This will just update the timestamp if score exists, or init if not
  }

  // Log a financial transaction (Bet/Win)
  Future<void> logTransaction(int mount, String reason, int newBalance) async {
    User? user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .add({
      'amount': mount,
      'reason': reason,
      'balanceAfter': newBalance,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveScore(int score) async {
    User? user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('leaderboard').doc(user.uid).set({
      // Only update score if it's higher (optional, but for now we sync current wallet)
      'score': score,
      'userId': user.uid,
      'lastUpdated': FieldValue.serverTimestamp(),
      'displayName': user.email ?? 'User ${user.uid.substring(0, 4)}',
    }, SetOptions(merge: true));
  }

  Future<void> updateUserStats(
      {required String userId,
      bool isStart = false,
      bool isCompletion = false}) async {
    final userRef = _firestore.collection('users').doc(userId);

    // We use FieldValue.increment to ensure atomic updates
    Map<String, dynamic> updates = {};
    if (isStart) {
      updates['sessions_started'] = FieldValue.increment(1);
    }
    if (isCompletion) {
      updates['sessions_completed'] = FieldValue.increment(1);
    }

    if (updates.isNotEmpty) {
      await userRef.set(updates, SetOptions(merge: true));
    }
  }

  Stream<List<Map<String, dynamic>>> getLeaderboard() {
    return _firestore
        .collection('users')
        .orderBy('score', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Calculate Integrity Score dynamically
        final started = (data['sessions_started'] ?? 0) as int;
        final completed = (data['sessions_completed'] ?? 0) as int;
        double integrity = 0.0;
        if (started > 0) {
          integrity = (completed / started) * 100;
        }

        return {
          'id': doc.id,
          'displayName': data['displayName'] ?? 'Anonymous',
          'score': data['score'] ?? 0,
          'integrity': integrity, // Added Integrity Score
          'sessions_completed': completed,
        };
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getUserHistory(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }
}
