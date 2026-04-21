import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cloud_sync_service.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

class SocialCirclesScreen extends StatefulWidget {
  const SocialCirclesScreen({super.key});

  @override
  State<SocialCirclesScreen> createState() => _SocialCirclesScreenState();
}

class _SocialCirclesScreenState extends State<SocialCirclesScreen> {
  List<Map<String, dynamic>> _friends = [];
  bool _isLoading = false;
  bool _isConnected = false;
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  void _checkConnection() {
    setState(() {
      _isConnected = CloudSyncService.isConnected;
    });
    if (_isConnected) {
      _loadFriends();
    }
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoading = true);
    final friends = await CloudSyncService.getFriends();
    setState(() {
      _friends = friends;
      _isLoading = false;
    });
  }

  Future<void> _addFriend() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isLoading = true);
    final success = await CloudSyncService.addFriend(email);
    
    if (success) {
      _emailController.clear();
      await _loadFriends();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Friend added!')),
        );
      }
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not find user with that email')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Social Circles'),
        actions: [
          if (_isConnected)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadFriends,
            ),
        ],
      ),
      body: !_isConnected
          ? _buildNotConnected()
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildFriendsList(),
    );
  }

  Widget _buildNotConnected() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Cloud Sync Not Connected',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to enable cloud sync and connect with friends',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _signInAnonymously,
              icon: const Icon(Icons.person),
              label: const Text('Continue anonymously'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsList() {
    return Column(
      children: [
        _buildAddFriendCard(),
        const Divider(),
        Expanded(
          child: _friends.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: _friends.length,
                  itemBuilder: (context, index) {
                    final friend = _friends[index];
                    return _buildFriendCard(friend);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAddFriendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Friend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    hintText: 'Enter friend\'s email',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _addFriend,
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFriendCard(Map<String, dynamic> friend) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.limeGreen.withOpacity(0.2),
            child: Text(
              (friend['displayName'] as String? ?? '?')[0].toUpperCase(),
              style: TextStyle(
                color: AppColors.limeGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend['displayName'] ?? 'Unknown',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Level ${friend['level']} | ${friend['streak']} day streak',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.limeGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${friend['streak']}🔥',
              style: TextStyle(
                color: AppColors.limeGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Friends Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add friends by their email address',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Future<void> _signInAnonymously() async {
    final user = await CloudSyncService.signInAnonymously();
    if (user != null) {
      setState(() => _isConnected = true);
      _loadFriends();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign in failed. Check Firebase setup.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}
