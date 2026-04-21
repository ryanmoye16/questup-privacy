import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class CloudSyncService {
  static final CloudSyncService _instance = CloudSyncService._();
  factory CloudSyncService() => _instance;
  CloudSyncService._();

  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  bool _isInitialized = false;

  static bool get isConnected => _instance._isInitialized && _instance._auth?.currentUser != null;

  /// Initialize Firebase - call this in main.dart before runApp
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _instance._auth = FirebaseAuth.instance;
      _instance._firestore = FirebaseFirestore.instance;
      _instance._isInitialized = true;
    } catch (e) {
      print('Firebase init failed: $e');
      // Firebase not configured - app works locally only
    }
  }

  /// Sign in with Google
  static Future<User?> signInWithGoogle() async {
    if (!_instance._isInitialized) return null;
    
    try {
      // Note: Google Sign In needs additional setup with google_sign_in package
      // and OAuth credentials in Firebase console
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      final result = await _instance._auth?.signInWithPopup(googleProvider);
      return result?.user;
    } catch (e) {
      print('Google sign in failed: $e');
      return null;
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    await _instance._auth?.signOut();
  }

  /// Get current user
  static User? get currentUser => _instance._auth?.currentUser;

  /// Save user data to cloud
  static Future<void> saveUserData(UserProfile user) async {
    if (!isConnected) return;
    
    try {
      await _instance._firestore?.collection('users')
          .doc(_instance._auth?.currentUser?.uid)
          .set(user.toJson(), SetOptions(merge: true));
    } catch (e) {
      print('Failed to save user data: $e');
    }
  }

  /// Load user data from cloud
  static Future<UserProfile?> loadUserData() async {
    if (!isConnected) return null;
    
    try {
      final doc = await _instance._firestore?.collection('users')
          .doc(_instance._auth?.currentUser?.uid)
          .get();
      if (doc?.data() != null) {
        return UserProfile.fromJson(doc!.data()!);
      }
    } catch (e) {
      print('Failed to load user data: $e');
    }
    return null;
  }

  /// Save habits to cloud
  static Future<void> saveHabits(List<Habit> habits) async {
    if (!isConnected) return;
    
    try {
      final habitsData = habits.map((h) => h.toJson()).toList();
      await _instance._firestore?.collection('users')
          .doc(_instance._auth?.currentUser?.uid)
          .collection('habits')
          .doc('all_habits')
          .set({'habits': habitsData});
    } catch (e) {
      print('Failed to save habits: $e');
    }
  }

  /// Load habits from cloud
  static Future<List<Habit>> loadHabits() async {
    if (!isConnected) return [];
    
    try {
      final doc = await _instance._firestore?.collection('users')
          .doc(_instance._auth?.currentUser?.uid)
          .collection('habits')
          .doc('all_habits')
          .get();
      if (doc?.data() != null) {
        final habitsList = doc!.data()!['habits'] as List;
        return habitsList.map((h) => Habit.fromJson(h)).toList();
      }
    } catch (e) {
      print('Failed to load habits: $e');
    }
    return [];
  }

  /// Add friend by email
  static Future<bool> addFriend(String email) async {
    if (!isConnected) return false;
    
    try {
      // Find user by email
      final users = await _instance._firestore?.collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (users?.docs.isEmpty ?? true) return false;
      
      final friendId = users!.docs.first.id;
      final myId = _instance._auth?.currentUser?.uid;
      
      // Add to friends collection for both users
      await _instance._firestore?.collection('users')
          .doc(myId)
          .collection('friends')
          .doc(friendId)
          .set({'joinedAt': FieldValue.serverTimestamp()});
      
      await _instance._firestore?.collection('users')
          .doc(friendId)
          .collection('friends')
          .doc(myId)
          .set({'joinedAt': FieldValue.serverTimestamp()});
      
      return true;
    } catch (e) {
      print('Failed to add friend: $e');
      return false;
    }
  }

  /// Get friends list
  static Future<List<Map<String, dynamic>>> getFriends() async {
    if (!isConnected) return [];
    
    try {
      final myId = _instance._auth?.currentUser?.uid;
      final friendsSnapshot = await _instance._firestore?.collection('users')
          .doc(myId)
          .collection('friends')
          .get();
      
      final friends = <Map<String, dynamic>>[];
      for (final doc in friendsSnapshot?.docs ?? []) {
        final friendData = await _instance._firestore?.collection('users')
            .doc(doc.id)
            .get();
        if (friendData?.data() != null) {
          friends.add({
            'id': doc.id,
            'displayName': friendData!.data()!['displayName'] ?? 'Unknown',
            'level': friendData.data()!['level'] ?? 1,
            'streak': friendData.data()!['longestStreak'] ?? 0,
          });
        }
      }
      return friends;
    } catch (e) {
      print('Failed to get friends: $e');
      return [];
    }
  }
}
