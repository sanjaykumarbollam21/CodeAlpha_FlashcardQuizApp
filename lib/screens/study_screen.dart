import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.cards, required this.title});
  final List<Flashcard> cards;
  final String title;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _index = 0;
  bool _showAnswer = false;

  Flashcard get _current => widget.cards[_index];

  void _move(int offset) {
    setState(() {
      _index = (_index + offset).clamp(0, widget.cards.length - 1).toInt();
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashcardProvider>();
    final current = _current;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('CARD ${_index + 1} OF ${widget.cards.length}',
                      style: Theme.of(context).textTheme.labelLarge),
                  Text(current.category,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (_index + 1) / widget.cards.length,
                minHeight: 5,
                borderRadius: BorderRadius.circular(8),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showAnswer = !_showAnswer),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 320),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _showAnswer
                            ? Icons.lightbulb_outline
                            : Icons.help_outline_rounded,
                        size: 34,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _showAnswer ? 'ANSWER' : 'QUESTION',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              letterSpacing: 1.4,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _showAnswer ? current.answer : current.question,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Tap card to ${_showAnswer ? 'see question' : 'reveal answer'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _index > 0 ? () => _move(-1) : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _index < widget.cards.length - 1
                          ? () => _move(1)
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () async {
                        await provider.toggleKnown(current, !current.isKnown);
                        setState(() {});
                      },
                      icon: Icon(current.isKnown
                          ? Icons.check_circle
                          : Icons.check_circle_outline),
                      label: Text(current.isKnown
                          ? 'Known'
                          : 'Mark as known'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        await provider.toggleKnown(current, false);
                        setState(() {});
                      },
                      child: const Text('Still learning'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
