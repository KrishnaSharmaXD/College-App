import 'package:flutter/material.dart';

class SuggestedPrompts extends StatelessWidget {
  final void Function(String) onPromptTap;
  const SuggestedPrompts({required this.onPromptTap, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Improve and add prompts based on college/student use case
    final prompts = [
      "Show my attendance summary",
      "What are my upcoming events?",
      "List homework or deadlines due this week",
      "Give me a study plan",
      "Any tips for preparing for semester exams?",
      "Who are the teachers for my subjects?",
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: prompts
          .map((prompt) => ActionChip(
                label: Text(prompt,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                backgroundColor: Colors.blue.shade50,
                labelStyle: const TextStyle(color: Colors.blue),
                onPressed: () => onPromptTap(prompt),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ))
          .toList(),
    );
  }
}
