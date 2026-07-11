import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../constants/storage_keys.dart';

/// Central cloud sync service for QuestUp
/// Handles Firebase Auth, Firestore reads/writes, and cloud data merging
class CloudSyncService {
  static final CloudSyncService _instance = CloudSyncService._();
  factory CloudSyncService() => _instance;
  CloudSyncService._();

  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  bool _isInitialized = false;
  bool _isSigningIn = false;

  // Track the auth state listener subscription to prevent memory leaks
  static StreamSubscription<User?>? _authStateSubscription;

  bool get isInitialized => _isInitialized;
  String? get _uid => _auth?.currentUser?.uid;
  User? get _user => _auth?.currentUser;
  static String? get userId => _instance._uid;
  static User? get currentUser => _instance._user;
  static bool get isSignedIn =>
      _instance._isInitialized && _instance._auth?.currentUser != null;

  /// Initialize Firebase and set up auth state listener.
  /// On web, Firebase requires `firebase_options.dart` (a generated
  /// `DefaultFirebaseOptions` constant). The plugin throws an
  /// `AssertionError` if it's missing, so we skip init on web rather
  /// than crashing.
  static Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint('CloudSyncService: skipped on web (no Firebase options).');
      return;
    }
    try {
      await Firebase.initializeApp();
      _instance._auth = FirebaseAuth.instance;
      _instance._firestore = FirebaseFirestore.instance;
      _instance._isInitialized = true;

      // Sign in anonymously by default so we have a user ID
      await _signInAnonymouslyIfNeeded();

      // Listen for auth state changes (handles token refresh, sign-out, etc.)
      // Store subscription to prevent memory leak
      _authStateSubscription = _instance._auth?.authStateChanges().listen(_instance._onAuthStateChanged);
    } catch (e) {
      debugPrint('CloudSyncService init failed: $e');
    }
  }

  /// Clean up resources - call when shutting down the service
  static void dispose() {
    _authStateSubscription?.cancel();
    _authStateSubscription = null;
  }

  static Future<void> _signInAnonymouslyIfNeeded() async {
    if (_instance._isSigningIn) return;
    if (_instance._auth?.currentUser != null) return;
    _instance._isSigningIn = true;
    try {
      await _instance._auth?.signInAnonymously();
    } catch (e) {
      debugPrint('Anonymous sign-in failed: $e');
    } finally {
      _instance._isSigningIn = false;
    }
  }

  void _onAuthStateChanged(User? user) {
    if (user != null) {
      debugPrint('CloudSyncService: user signed in ${user.uid}');
      _syncDataOnAuth(user);
    } else {
      debugPrint('CloudSyncService: user signed out');
    }
  }

  Future<void> _syncDataOnAuth(User user) async {
    // Sync local habits to cloud when user signs in
    // This ensures anonymous data is backed up or new sign-in has latest data
    try {
      final habits = await loadHabits();
      if (habits != null && habits.isNotEmpty) {
        // Local habits exist, save them to cloud
        await saveHabits(habits);
        debugPrint('CloudSyncService: synced ${habits.length} habits for ${user.uid}');
      }
    } catch (e) {
      debugPrint('CloudSyncService: failed to sync data on auth: $e');
    }
  }

  /// Sign in with email and password
  static Future<AuthResult> signInWithEmail(
      String email, String password) async {
    if (!_instance._isInitialized) {
      return AuthResult(success: false, message: 'Cloud not available');
    }
    try {
      final result = await _instance._auth?.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result?.user != null) {
        return AuthResult(
            success: true, message: 'Success', user: result!.user);
      }
      return AuthResult(success: false, message: 'Sign in failed');
    } on FirebaseAuthException catch (e) {
      return AuthResult(
          success: false, message: _authErrorMessage(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'Sign in failed: $e');
    }
  }

  /// Sign up with email and password
  static Future<AuthResult> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    if (!_instance._isInitialized) {
      return AuthResult(success: false, message: 'Cloud not available');
    }
    try {
      final result = await _instance._auth?.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result?.user != null) {
        // Update display name
        await result!.user!.updateDisplayName(displayName);
        // Create user document in Firestore
        await _instance._createUserDocument(result.user!,
            displayName: displayName);
        // Resolve any pending buddy invites for this email
        await resolveBuddyInvites(email);
        return AuthResult(
            success: true, message: 'Success', user: result.user);
      }
      return AuthResult(success: false, message: 'Sign up failed');
    } on FirebaseAuthException catch (e) {
      return AuthResult(
          success: false, message: _authErrorMessage(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'Sign up failed: $e');
    }
  }

  /// Sign out — clears the Firebase session and wipes all locally-cached
  /// data (user profile, habits, quest chains, settings, premium status,
  /// widget data, etc.) so the next user on the same device doesn't
  /// inherit the previous user's state. The providers hold in-memory copies
  /// that are replaced on the next app launch when the onboarding flow
  /// re-creates them.
  ///
  /// The app will show the auth screen; anonymous mode is not re-created
  /// automatically. This gives users a proper "signed out" state.
  static Future<void> signOut() async {
    try {
      await _instance._auth?.signOut();
    } catch (e) {
      debugPrint('Sign out failed: $e');
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in StorageKeys.all) {
        await prefs.remove(key);
      }
    } catch (e) {
      debugPrint('Failed to clear local data on sign out: $e');
    }
  }

  /// Sign in with Google
  static Future<AuthResult> signInWithGoogle({
    required String idToken,
    required String accessToken,
  }) async {
    if (!_instance._isInitialized) {
      return AuthResult(success: false, message: 'Cloud not available');
    }
    try {
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );
      final currentUser = _instance._auth?.currentUser;

      // If there's an anonymous user, link Google to preserve local data.
      // linkWithCredential converts anonymous → permanent Google user.
      // The anonymous UID is preserved after linking, so Firestore data
      // stored under that UID (habits, profile) remains accessible.
      if (currentUser != null && currentUser.isAnonymous) {
        try {
          final result = await currentUser.linkWithCredential(credential);
          if (result.user != null) {
            await _instance._createUserDocument(
              result.user!,
              displayName: result.user!.displayName ?? 'Adventurer',
            );
            return AuthResult(
              success: true,
              message: 'Success',
              user: result.user,
            );
          }
        } on FirebaseAuthException catch (e) {
          // If credential already in use, Google account exists - sign in instead
          if (e.code == 'credential-already-in-use') {
            final result = await _instance._auth?.signInWithCredential(credential);
            if (result?.user != null) {
              await _instance._createUserDocument(
                result!.user!,
                displayName: result.user!.displayName ?? 'Adventurer',
              );
              return AuthResult(
                success: true,
                message: 'Success',
                user: result.user,
              );
            }
          }
          // For other errors, re-throw
          rethrow;
        }
      }

      // Otherwise sign in with Google directly (new account)
      final result = await _instance._auth?.signInWithCredential(credential);
      if (result?.user != null) {
        await _instance._createUserDocument(
          result!.user!,
          displayName: result.user!.displayName ?? 'Adventurer',
        );
        return AuthResult(
          success: true,
          message: 'Success',
          user: result.user,
        );
      }
      return AuthResult(success: false, message: 'Google sign in failed');
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        message: _authErrorMessage(e.code),
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Google sign in failed: $e');
    }
  }

  /// Link anonymous account with email/password (keeps existing data)
  static Future<AuthResult> linkAccount(
    String email,
    String password,
    String displayName,
  ) async {
    if (!_instance._isInitialized) {
      return AuthResult(success: false, message: 'Cloud not available');
    }
    try {
      final credential =
          EmailAuthProvider.credential(email: email, password: password);
      final result =
          await _instance._auth?.currentUser?.linkWithCredential(credential);
      if (result?.user != null) {
        await result!.user!.updateDisplayName(displayName);
        // Ensure Firestore user doc exists with email (for buddy lookup)
        await _instance._createUserDocument(result.user!, displayName: displayName);
        // Resolve any pending buddy invites for this email
        await resolveBuddyInvites(email);
        // Merge any anonymous data with the new permanent account
        await _instance._mergeAnonymousData(result.user!);
        return AuthResult(
            success: true, message: 'Success', user: result.user);
      }
      return AuthResult(success: false, message: 'Link failed');
    } on FirebaseAuthException catch (e) {
      return AuthResult(
          success: false, message: _authErrorMessage(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'Link failed: $e');
    }
  }

  static String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'user-mismatch':
        return 'Invalid email or password';
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      default:
        return 'Authentication failed (code: $code)';
    }
  }

  Future<void> _createUserDocument(User user,
      {String displayName = 'Adventurer'}) async {
    if (_firestore == null) return;
    try {
      await _firestore!.collection('users').doc(user.uid).set({
        'displayName': displayName,
        'email': user.email ?? '',
        'level': 1,
        'currentXp': 0,
        'xpToNextLevel': 100,
        'totalXpEarned': 0,
        'health': 100,
        'maxHealth': 100,
        'mana': 50,
        'maxMana': 50,
        'totalQuestsCompleted': 0,
        'longestStreak': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'premium': false,
        'premiumPurchaseType': '',
        'premiumSince': null,
      }, SetOptions(merge: true));
      // Index email for buddy lookup
      final email = user.email?.trim().toLowerCase();
      if (email != null && email.isNotEmpty) {
        await _firestore!.collection('users_by_email').doc(email).set({
          'uid': user.uid,
          'displayName': displayName,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to create user doc: $e');
    }
  }

  Future<void> _mergeAnonymousData(User user) async {
    // When linking anonymous to Google, use linkWithCredential which preserves the
    // anonymous UID, so Firestore data stored under that UID remains accessible.
    // Habits sync to Firestore via UserProvider in real-time, so no separate local
    // data migration is needed here.
    debugPrint('Merged anonymous data for ${user.uid}');
  }

  // ─── User data ────────────────────────────────────────────────────────────

  static Future<UserProfile?> loadUserProfile() async {
    if (!_instance._isInitialized || _instance._uid == null) return null;
    try {
      final doc = await _instance._firestore?.collection('users')
          .doc(_instance._uid)
          .get();
      if (doc?.data() != null) {
        return UserProfile.fromJson(doc!.data()!);
      }
    } catch (e) {
      debugPrint('Failed to load user profile: $e');
    }
    return null;
  }

  static Future<void> saveUserProfile(UserProfile user) async {
    if (!_instance._isInitialized || _instance._uid == null) return;
    try {
      final data = user.toJson();
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _instance._firestore?.collection('users')
          .doc(_instance._uid)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save user profile: $e');
    }
  }

  // ─── Premium status ───────────────────────────────────────────────────────

  static Future<bool> loadPremiumStatus() async {
    if (!_instance._isInitialized || _instance._uid == null) return false;
    try {
      final doc = await _instance._firestore?.collection('users')
          .doc(_instance._uid)
          .get();
      return doc?.data()?['premium'] ?? false;
    } catch (e) {
      debugPrint('Failed to load premium status: $e');
      return false;
    }
  }

  /// Save premium status to Firestore.
  ///
  /// **Note:** `firestore.rules` deny client writes to `premium`,
  /// `premiumPurchaseType`, and `premiumSince` fields. This call will
  /// silently fail (PERMISSION_DENIED). Premium status is written
  /// server-side by the RevenueCat webhook Cloud Function at
  /// `functions/revenuecatWebhook.js`. Deploy with:
  /// `firebase deploy --only functions`
  /// Premium status is also validated client-side via RevenueCat SDK
  /// + SharedPreferences cache for offline support.
  static Future<void> savePremiumStatus({
    required bool isPremium,
    required String purchaseType,
    DateTime? since,
  }) async {
    if (!_instance._isInitialized || _instance._uid == null) return;
    try {
      await _instance._firestore?.collection('users').doc(_instance._uid).set({
        'premium': isPremium,
        'premiumPurchaseType': purchaseType,
        'premiumSince': since?.toIso8601String(),
        'premiumUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save premium status: $e');
    }
  }

  // ─── Habits ────────────────────────────────────────────────────────────────

  static Future<List<Habit>?> loadHabits() async {
    if (!_instance._isInitialized || _instance._uid == null) return null;
    try {
      final doc = await _instance._firestore?.collection('users')
          .doc(_instance._uid)
          .collection('habits')
          .doc('all_habits')
          .get();
      if (doc?.data() != null) {
        final habitsList = doc!.data()!['habits'] as List?;
        if (habitsList != null) {
          return habitsList.map((h) => Habit.fromJson(h)).toList();
        }
      }
    } catch (e) {
      debugPrint('Failed to load habits from cloud: $e');
    }
    return null;
  }

  static Future<void> saveHabits(List<Habit> habits) async {
    if (!_instance._isInitialized || _instance._uid == null) return;
    try {
      final habitsData = habits.map((h) => h.toJson()).toList();
      await _instance._firestore?.collection('users')
          .doc(_instance._uid)
          .collection('habits')
          .doc('all_habits')
          .set({
        'habits': habitsData,
        'savedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save habits to cloud: $e');
    }
  }

  /// Save a pending buddy invite for an email that doesn't have a QuestUp account yet.
  /// When the user signs up, resolveBuddyInvites() is called to auto-link them.
  static Future<bool> sendBuddyInvite(String inviteeEmail) async {
    final uid = _instance._uid;
    if (!_instance._isInitialized || uid == null) return false;
    final normalized = inviteeEmail.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    try {
      await _instance._firestore!.collection('pending_buddy_invites')
          .doc(normalized).set({
        'invitedEmail': normalized,
        'invitedByUid': uid,
        'sentAt': FieldValue.serverTimestamp(),
        'resolved': false,
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Failed to send buddy invite: $e');
      return false;
    }
  }

  /// Called on sign-up / account creation. Resolves any pending invites by auto-adding
  /// the new user as a buddy to the inviter.
  static Future<void> resolveBuddyInvites(String newUserEmail) async {
    if (!_instance._isInitialized || _instance._uid == null) return;
    final normalized = newUserEmail.trim().toLowerCase();
    if (normalized.isEmpty) return;
    try {
      final inviteDoc = await _instance._firestore!
          .collection('pending_buddy_invites').doc(normalized).get();
      if (inviteDoc.data() == null || inviteDoc.data()!['resolved'] == true) return;

      final inviterUid = inviteDoc.data()!['invitedByUid'] as String;
      final [inviterDoc, newUserDoc] = await Future.wait([
        _instance._firestore!.collection('users').doc(inviterUid).get(),
        _instance._firestore!.collection('users').doc(_instance._uid).get(),
      ]);
      final newUser = newUserDoc.data() ?? {};

      // Add new user to inviter's buddy list
      await _instance._firestore!
          .collection('users').doc(inviterUid)
          .collection('buddies').doc(_instance._uid!).set({
        'uid': _instance._uid,
        'displayName': newUser['displayName'] ?? 'Unknown',
        'addedAt': FieldValue.serverTimestamp(),
        'level': newUser['level'] ?? 1,
        'streak': newUser['longestStreak'] ?? 0,
      });
      // Mark invite resolved
      await inviteDoc.reference.update({'resolved': true});
    } catch (e) {
      debugPrint('Failed to resolve buddy invites: $e');
    }
  }
}

class AuthResult {
  final bool success;
  final String message;
  final User? user;
  AuthResult({required this.success, required this.message, this.user});
}
