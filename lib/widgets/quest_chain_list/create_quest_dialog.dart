import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/quest_chain.dart';
import '../../providers/quest_chain_provider.dart';

/// Dialog content for creating a custom quest chain.
class CreateQuestDialogContent extends StatefulWidget {
  const CreateQuestDialogContent({super.key});

  @override
  State<CreateQuestDialogContent> createState() => _CreateQuestDialogContentState();
}

class _CreateQuestDialogContentState extends State<CreateQuestDialogContent> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Custom Quest'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Quest Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty) {
              final quest = QuestChain(
                id: const Uuid().v4(),
                title: _titleController.text,
                description: _descController.text,
                steps: [
                  QuestStep(title: 'Step 1', dayOffset: 0),
                  QuestStep(title: 'Step 2', dayOffset: 1),
                  QuestStep(title: 'Step 3', dayOffset: 2),
                ],
              );
              context.read<QuestChainProvider>().startQuestChain(quest);
              Navigator.pop(context);
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
