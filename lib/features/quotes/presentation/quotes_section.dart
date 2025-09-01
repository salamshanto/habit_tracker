import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../widgets/ui.dart';
import '../data/quotes_repository.dart';
import '../domain/quote.dart';

class QuotesSection extends ConsumerStatefulWidget {
  const QuotesSection({super.key});

  @override
  ConsumerState<QuotesSection> createState() => _QuotesSectionState();
}

class _QuotesSectionState extends ConsumerState<QuotesSection> {
  List<Quote> _quotes = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(quotesRepositoryProvider);
      _quotes = await repo.fetchRandom(count: 5);
    } catch (e) {
      if (mounted) showSnack(context, 'Failed to load quotes: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor.withValues(alpha: 0.1),
                Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.format_quote,
                  color: Theme.of(context).primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Inspiration',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Get motivated with inspiring quotes',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _loading ? null : _loadQuotes,
                icon: _loading 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: Text(_loading ? 'Loading...' : 'Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        if (_loading)
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading inspiring quotes...'),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: _quotes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.format_quote,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No quotes available',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap refresh to load inspiring quotes',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _quotes.length,
                    itemBuilder: (context, index) {
                      final q = _quotes[index];

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.format_quote,
                                      color: Theme.of(context).primaryColor.withValues(alpha: 0.7),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        q.text,
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontStyle: FontStyle.italic,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '— ${q.author}',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (uid != null)
                                      StreamBuilder<List<Quote>>(
                                        stream: ref.read(quotesRepositoryProvider).watchFavorites(uid),
                                        builder: (context, snapshot) {
                                          final favorites = snapshot.data ?? [];
                                          final isFavorited = favorites.any((fav) => fav.id == q.id);

                                          return Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.copy),
                                                onPressed: () => copyToClipboard(context, q.text),
                                                tooltip: 'Copy quote',
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  isFavorited ? Icons.favorite : Icons.favorite_border,
                                                  color: isFavorited ? Colors.red : Colors.grey,
                                                ),
                                                onPressed: () async {
                                                  final currentContext = context;
                                                  final repo = ref.read(quotesRepositoryProvider);
                                                  if (isFavorited) {
                                                    await repo.removeFavorite(uid, q.id);
                                                    if (mounted && currentContext.mounted) {
                                                      showSnack(currentContext, 'Removed from favorites');
                                                    }
                                                  } else {
                                                    await repo.addFavorite(uid, q);
                                                    if (mounted && currentContext.mounted) {
                                                      showSnack(currentContext, 'Added to favorites');
                                                    }
                                                  }
                                                },
                                                tooltip: isFavorited ? 'Remove from favorites' : 'Add to favorites',
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
      ],
    );
  }
}