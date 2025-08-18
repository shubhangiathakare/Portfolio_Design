import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  static Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      await _ensureSignedIn();
    } catch (_) {
      // In this environment Firebase may not be configured; ignore.
    }
  }

  static Future<void> _ensureSignedIn() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  }

  static DatabaseReference sosEventsRef() {
    return FirebaseDatabase.instance.ref('sos_events');
  }
}