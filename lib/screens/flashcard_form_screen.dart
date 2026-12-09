import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';

class FlashcardFormScreen extends StatefulWidget {
  const FlashcardFormScreen({super.key, this.flashcard});
  final Flashcard? flashcard;

  @override
  State<FlashcardFormScreen> createState() => _FlashcardFormScreenState();
}

class _FlashcardFormScreenState extends State<FlashcardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;
  late final TextEditingController _answerController;
  late final TextEditingController _categoryController;
  bool _isKnown = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final card = widget.flashcard;
    _questionController = TextEditingController(text: card?.question ?? '');
    _answerController = TextEditingController(text: card?.answer ?? '');
    _categoryController =
        TextEditingController(text: card?.category ?? 'General');
    _isKnown = card?.isKnown ?? false;
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.flashcard;
    final card = Flashcard(
      id: old?.id,
      question: _questionController.text.trim(),
      answer: _answerController.text.trim(),
      category: _categoryController.text.trim(),
      isKnown: _isKnown,
      createdAt: old?.createdAt ?? DateTime.now(),
    );
    final provider = context.read<FlashcardProvider>();
    if (old == null) {
      await provider.addFlashcard(card);
    } else {
      await provider.updateFlashcard(card);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.flashcard != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit flashcard' : 'New flashcard'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Build your knowledge',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
              const SizedBox(height: 8),
              Text('Write a clear prompt and a short, useful answer.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 26),
              Text('QUESTION', style: _labelStyle(context)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _questionController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'e.g. What is an algorithm?',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a question'
                        : null,
              ),
              const SizedBox(height: 20),
              Text('ANSWER', style: _labelStyle(context)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _answerController,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Write the answer here...',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter an answer'
                        : null,
              ),
              const SizedBox(height: 20),
              Text('CATEGORY', style: _labelStyle(context)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _categoryController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. Computer Science',
                  prefixIcon: Icon(Icons.folder_outlined),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a category'
                        : null,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I already know this'),
                subtitle: const Text('Mark this card as mastered'),
                value: _isKnown,
                onChanged: (value) => setState(() => _isKnown = value),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Text(_saving
                      ? 'Saving...'
                      : isEditing
                          ? 'Save changes'
                          : 'Create flashcard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          );
}
