import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quest_chain.dart';
import '../constants/storage_keys.dart';

class QuestChainProvider extends ChangeNotifier {
  List<QuestChain> _activeQuests = [];
  List<QuestChain> _completedQuests = [];
  bool _isLoading = true;

  QuestChainProvider() {
    loadQuests();
  }

  List<QuestChain> get activeQuests => _activeQuests;
  List<QuestChain> get completedQuests => _completedQuests;
  bool get isLoading => _isLoading;

  int get activeCount => _activeQuests.where((q) => !q.isCompleted).length;
  int get completedCount => _completedQuests.length;

  Future<void> loadQuests() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final activeJson = prefs.getStringList(StorageKeys.activeQuestChains) ?? [];
    final completedJson = prefs.getStringList(StorageKeys.completedQuestChains) ?? [];

    _activeQuests = activeJson.map((j) => QuestChain.fromJson(jsonDecode(j))).toList();
    _completedQuests = completedJson.map((j) => QuestChain.fromJson(jsonDecode(j))).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveQuests() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      StorageKeys.activeQuestChains,
      _activeQuests.map((q) => jsonEncode(q.toJson())).toList(),
    );
    await prefs.setStringList(
      StorageKeys.completedQuestChains,
      _completedQuests.map((q) => jsonEncode(q.toJson())).toList(),
    );
  }

  Future<void> startQuestChain(QuestChain quest) async {
    final started = quest.copyWith(startedAt: DateTime.now());
    _activeQuests.add(started);
    await _saveQuests();
    notifyListeners();
  }

  Future<void> completeStep(String questId, int stepIndex) async {
    final questIndex = _activeQuests.indexWhere((q) => q.id == questId);
    if (questIndex < 0) return;

    final quest = _activeQuests[questIndex];
    if (stepIndex < 0 || stepIndex >= quest.steps.length) return;

    final updatedSteps = List<QuestStep>.from(quest.steps);
    updatedSteps[stepIndex] = updatedSteps[stepIndex].copyWith(
      status: QuestStepStatus.completed,
    );

    final updatedQuest = quest.copyWith(
      steps: updatedSteps,
      currentStep: stepIndex + 1,
      isCompleted: stepIndex == quest.steps.length - 1,
      completedAt: stepIndex == quest.steps.length - 1 ? DateTime.now() : null,
    );

    _activeQuests[questIndex] = updatedQuest;

    // Move to completed if finished
    if (updatedQuest.isCompleted) {
      _activeQuests.removeAt(questIndex);
      _completedQuests.add(updatedQuest);
    }

    await _saveQuests();
    notifyListeners();
  }

  Future<void> skipStep(String questId, int stepIndex) async {
    final questIndex = _activeQuests.indexWhere((q) => q.id == questId);
    if (questIndex < 0) return;

    final quest = _activeQuests[questIndex];
    final updatedSteps = List<QuestStep>.from(quest.steps);
    updatedSteps[stepIndex] = updatedSteps[stepIndex].copyWith(
      status: QuestStepStatus.skipped,
    );

    final updatedQuest = quest.copyWith(
      steps: updatedSteps,
      currentStep: stepIndex + 1,
    );

    _activeQuests[questIndex] = updatedQuest;
    await _saveQuests();
    notifyListeners();
  }

  Future<void> abandonQuest(String questId) async {
    _activeQuests.removeWhere((q) => q.id == questId);
    await _saveQuests();
    notifyListeners();
  }

  Future<void> resetQuest(String questId) async {
    final index = _completedQuests.indexWhere((q) => q.id == questId);
    if (index < 0) return;

    final quest = _completedQuests[index];
    final resetSteps = quest.steps.map((s) => s.copyWith(status: QuestStepStatus.pending)).toList();
    final resetQuest = quest.copyWith(
      steps: resetSteps,
      startedAt: DateTime.now(),
      completedAt: null,
      isCompleted: false,
      currentStep: 0,
    );

    _completedQuests.removeAt(index);
    _activeQuests.add(resetQuest);
    await _saveQuests();
    notifyListeners();
  }
}
