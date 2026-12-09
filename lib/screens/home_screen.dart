import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';
import 'flashcard_form_screen.dart';
import 'study_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashcardProvider>();
    final categories = ['All', ...provider.categories];
    final cards = provider.cardsForCategory(_selectedCategory).where((card) {
      final query = _search.toLowerCase();
      return card.question.toLowerCase().contains(query) ||
          card.answer.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Theme settings',
            onPressed: () => _showThemeSheet(context, provider),
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  Text('A little progress, every day.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          )),
                  const SizedBox(height: 20),
                  _OverviewCard(
                    total: provider.totalCount,
                    known: provider.knownCount,
                    learning: provider.learningCount,
                  ),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Your library',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${provider.totalCount} cards',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (value) => setState(() => _search = value),
                    decoration: const InputDecoration(
                      hintText: 'Search questions or answers',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final selected = category == _selectedCategory;
                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (cards.isEmpty)
                    _EmptyState(
                      hasCards: provider.totalCount > 0,
                      onAdd: () => _openForm(context),
                    )
                  else ...[
                    if (cards.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StudyScreen(
                                cards: cards,
                                title: _selectedCategory == 'All'
                                    ? 'Study session'
                                    : _selectedCategory,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Start studying'),
                        ),
                      ),
                    const SizedBox(height: 12),
                    ...cards.map((card) => _FlashcardListTile(card: card)),
                  ],
                ],
              ),
            ),
    );
  }

  Future<void> _openForm(BuildContext context, {Flashcard? card}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlashcardFormScreen(flashcard: card),
      ),
    );
  }

  void _showThemeSheet(
      BuildContext context, FlashcardProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _ThemeOption(
                title: 'System default',
                icon: Icons.settings_suggest_outlined,
                selected: provider.themeMode == ThemeMode.system,
                onTap: () => provider.setThemeMode(ThemeMode.system),
              ),
              _ThemeOption(
                title: 'Light',
                icon: Icons.light_mode_outlined,
                selected: provider.themeMode == ThemeMode.light,
                onTap: () => provider.setThemeMode(ThemeMode.light),
              ),
              _ThemeOption(
                title: 'Dark',
                icon: Icons.dark_mode_outlined,
                selected: provider.themeMode == ThemeMode.dark,
                onTap: () => provider.setThemeMode(ThemeMode.dark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard(
      {required this.total, required this.known, required this.learning});
  final int total;
  final int known;
  final int learning;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : known / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your progress',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                _Stat(value: '$total', label: 'Total cards'),
                _Stat(value: '$known', label: 'Known'),
                _Stat(value: '$learning', label: 'Learning'),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text('${(progress * 100).round()}% mastered',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

class _FlashcardListTile extends StatelessWidget {
  const _FlashcardListTile({required this.card});
  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FlashcardProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          title: Text(card.question,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Text(card.category),
                const SizedBox(width: 8),
                if (card.isKnown)
                  const Icon(Icons.check_circle,
                      size: 14, color: Colors.green),
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlashcardFormScreen(flashcard: card),
                  ),
                );
              } else if (value == 'delete') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete flashcard?'),
                    content: const Text('This card will be removed permanently.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && card.id != null) {
                  await provider.deleteFlashcard(card.id!);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasCards, required this.onAdd});
  final bool hasCards;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 38),
        child: Column(
          children: [
            Icon(hasCards ? Icons.search_off : Icons.style_outlined,
                size: 42, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(hasCards ? 'No matching cards' : 'Your library is empty',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              hasCards
                  ? 'Try another search or category.'
                  : 'Create your first flashcard to get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (!hasCards) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add flashcard')),
            ],
          ],
        ),
      );
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: selected ? const Icon(Icons.check) : null,
        onTap: () {
          onTap();
          Navigator.pop(context);
        },
      );
}
