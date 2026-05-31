import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'premium_service.dart';

class AccountabilityService extends ChangeNotifier {
  final List<AccountabilityBuddy> _buddies = [];
  bool _isPremium = false;
  bool _isLoading = false;
  PremiumService? _watchedPremiumService;
  VoidCallback? _premiumListener;

  List<AccountabilityBuddy> get buddies => _buddies;
  bool get hasBuddy => _buddies.isNotEmpty;
  bool get isLoading => _isLoading;

  void setPremium(bool isPremium) {
    _isPremium = isPremium;
    notifyListeners();
  }

  // Call this after premiumService is available, to stay in sync
  void watchPremium(PremiumService premiumService) {
    // Remove any previous listener to prevent leaks
    _removePremiumListener();
    _watchedPremiumService = premiumService;
    _premiumListener = () => setPremium(premiumService.isPremium);
    premiumService.addListener(_premiumListener!);
    setPremium(premiumService.isPremium);
  }

  @override
  void dispose() {
    _removePremiumListener();
    super.dispose();
  }

  void _removePremiumListener() {
    if (_watchedPremiumService != null && _premiumListener != null) {
      _watchedPremiumService!.removeListener(_premiumListener!);
    }
    _watchedPremiumService = null;
    _premiumListener = null;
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

      // Fetch buddy's habits for today's completion count
      final habitsSnap = await _fs.collection('users').doc(buddyUid).collection('habits').doc('all_habits').get();
      int completedToday = 0;
      int totalHabits = 0;
      final now = DateTime.now();
      if (habitsSnap.data() != null) {
        final habitsData = habitsSnap.data()!['habits'] as List? ?? [];
        for (final h in habitsData) {
          totalHabits++;
          final history = (h['completionHistory'] as List?)?.cast<String>() ?? [];
          if (history.any((dateStr) {
            try {
              final d = DateTime.parse(dateStr);
              return d.year == now.year && d.month == now.month && d.day == now.day;
            } catch (e) {
              return false;
            }
          })) {
            completedToday++;
          }
        }
      }

      _buddies.add(AccountabilityBuddy(
        id: buddyUid,
        name: profile['displayName'] ?? 'Unknown',
        addedAt: DateTime.now(),
        level: profile['level'] ?? 1,
        streakDays: profile['longestStreak'] ?? 0,
        completedToday: completedToday,
        totalHabits: totalHabits,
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
    if (_buddies.isEmpty) return;

    try {
      // Batch all buddy user doc reads first
      final userDocs = await Future.wait(
        _buddies.map((b) => _fs.collection('users').doc(b.id).get()),
      );

      // Then batch all habit doc reads
      final habitDocs = await Future.wait(
        _buddies.map((b) => _fs.collection('users').doc(b.id).collection('habits').doc('all_habits').get()),
      );

      final now = DateTime.now();
      for (int i = 0; i < _buddies.length; i++) {
        final buddy = _buddies[i];
        final d = userDocs[i].data();
        final habitsData = habitDocs[i].data()?['habits'] as List?;
        int completedToday = 0;
        int totalHabits = 0;

        if (habitsData != null) {
          for (final h in habitsData) {
            final history = (h['completionHistory'] as List?)?.cast<String>() ?? [];
            final isToday = history.any((dateStr) {
              try {
                final dt = DateTime.parse(dateStr);
                return dt.year == now.year && dt.month == now.month && dt.day == now.day;
              } catch (_) {
                return false;
              }
            });
            if (isToday) completedToday++;
            totalHabits++;
          }
        }

        _buddies[i] = buddy.copyWith(
          name: d?['displayName'] ?? buddy.name,
          level: d?['level'] ?? buddy.level,
          streakDays: d?['longestStreak'] ?? buddy.streakDays,
          completedToday: completedToday,
          totalHabits: totalHabits,
        );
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
  final int completedToday;
  final int totalHabits;

  AccountabilityBuddy({
    required this.id,
    required this.name,
    required this.addedAt,
    this.avatarUrl,
    this.level = 1,
    this.streakDays = 0,
    this.completedToday = 0,
    this.totalHabits = 0,
  });

  AccountabilityBuddy copyWith({
    String? id,
    String? name,
    DateTime? addedAt,
    String? avatarUrl,
    int? level,
    int? streakDays,
    int? completedToday,
    int? totalHabits,
  }) {
    return AccountabilityBuddy(
      id: id ?? this.id,
      name: name ?? this.name,
      addedAt: addedAt ?? this.addedAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      completedToday: completedToday ?? this.completedToday,
      totalHabits: totalHabits ?? this.totalHabits,
    );
  }
}
