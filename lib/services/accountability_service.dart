import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'premium_service.dart';

class AccountabilityService extends ChangeNotifier {
  final List<AccountabilityBuddy> _buddies = [];
  bool _isPremium = false;
  bool _isLoading = false;

  List<AccountabilityBuddy> get buddies => _buddies;
  bool get hasBuddy => _buddies.isNotEmpty;
  bool get isLoading => _isLoading;

  void setPremium(bool isPremium) {
    _isPremium = isPremium;
    notifyListeners();
  }

  // Call this after premiumService is available, to stay in sync
  void watchPremium(PremiumService premiumService) {
    premiumService.addListener(() {
      setPremium(premiumService.isPremium);
    });
    setPremium(premiumService.isPremium);
  }

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  FirebaseFirestore get _fs => FirebaseFirestore.instance;

  Future<void> loadBuddies() async {
    final uid = _uid;
    if (uid == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await _fs.collection('users').doc(uid).collection('buddies').get();
      _buddies.clear();
      for (final doc in snap.docs) {
        final d = doc.data();
        _buddies.add(AccountabilityBuddy(
          id: d['uid'] ?? doc.id,
          name: d['displayName'] ?? 'Unknown',
          addedAt: (d['addedAt'] is Timestamp)
              ? (d['addedAt'] as Timestamp).toDate()
              : DateTime.now(),
          level: d['level'] ?? 1,
          streakDays: d['streak'] ?? 0,
        ));
      }
    } catch (e) {
      debugPrint('Failed to load buddies: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> addBuddyByEmail(String email) async {
    final uid = _uid;
    if (uid == null) return {'error': 'Not signed in'};
    if (!_isPremium && _buddies.isNotEmpty) {
      return {'error': 'Add more buddies with Premium!'};
    }
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return {'error': 'Enter a valid email'};

    try {
      // Look up user by email
      final doc = await _fs.collection('users_by_email').doc(normalized).get();
      if (doc.data() == null) {
        // No existing user — send a pending invite instead
        final saved = await _addBuddyInvite(normalized);
        if (saved) {
          return {'invite_sent': true, 'email': normalized};
        }
        return {'error': 'Failed to send invite. Try again.'};
      }
      final buddyUid = doc.data()!['uid'] as String;
      if (buddyUid == uid) {
        return {'error': "You can't add yourself as a buddy"};
      }

      // Check if already added
      final existing = await _fs.collection('users').doc(uid).collection('buddies').doc(buddyUid).get();
      if (existing.data() != null) {
        return {'error': 'This user is already your buddy'};
      }

      // Fetch buddy profile data
      final profileSnap = await _fs.collection('users').doc(buddyUid).get();
      final profile = profileSnap.data() ?? {};

      // Save to buddies subcollection
      await _fs.collection('users').doc(uid).collection('buddies').doc(buddyUid).set({
        'uid': buddyUid,
        'displayName': profile['displayName'] ?? 'Unknown',
        'addedAt': FieldValue.serverTimestamp(),
        'level': profile['level'] ?? 1,
        'streak': profile['longestStreak'] ?? 0,
      });

      _buddies.add(AccountabilityBuddy(
        id: buddyUid,
        name: profile['displayName'] ?? 'Unknown',
        addedAt: DateTime.now(),
        level: profile['level'] ?? 1,
        streakDays: profile['longestStreak'] ?? 0,
      ));
      notifyListeners();
      return {'success': true};
    } catch (e) {
      debugPrint('Failed to add buddy: $e');
      return {'error': 'Failed to add buddy. Try again.'};
    }
  }

  Future<void> syncBuddyData() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      for (int i = 0; i < _buddies.length; i++) {
        final buddy = _buddies[i];
        final doc = await _fs.collection('users').doc(buddy.id).get();
        final d = doc.data();
        if (d != null) {
          _buddies[i] = buddy.copyWith(
            name: d['displayName'] ?? buddy.name,
            level: d['level'] ?? buddy.level,
            streakDays: d['longestStreak'] ?? buddy.streakDays,
          );
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to sync buddy data: $e');
    }
  }

  Future<void> removeBuddy(String buddyUid) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _fs.collection('users').doc(uid).collection('buddies').doc(buddyUid).delete();
      _buddies.removeWhere((b) => b.id == buddyUid);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to remove buddy: $e');
    }
  }

  // Legacy signature kept for backwards compatibility
  Future<void> addBuddy(String name, String userId) async {
    // no-op for legacy callers — use addBuddyByEmail instead
  }

  Future<bool> _addBuddyInvite(String email) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _fs.collection('pending_buddy_invites').doc(email).set({
        'invitedEmail': email,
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
}

class AccountabilityBuddy {
  final String id;
  final String name;
  final DateTime addedAt;
  final String? avatarUrl;
  final int level;
  final int streakDays;

  AccountabilityBuddy({
    required this.id,
    required this.name,
    required this.addedAt,
    this.avatarUrl,
    this.level = 1,
    this.streakDays = 0,
  });

  AccountabilityBuddy copyWith({
    String? id,
    String? name,
    DateTime? addedAt,
    String? avatarUrl,
    int? level,
    int? streakDays,
  }) {
    return AccountabilityBuddy(
      id: id ?? this.id,
      name: name ?? this.name,
      addedAt: addedAt ?? this.addedAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
    );
  }
}
