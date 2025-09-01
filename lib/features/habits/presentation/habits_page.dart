import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';
import 'habit_editor_page.dart';
import 'habit_detail_page.dart';
import '../../quotes/presentation/quotes_section.dart';
import '../../auth/data/auth_repository.dart';
import '../../../widgets/ui.dart';
import '../../../core/utils.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Not authenticated')));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.track_changes,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Habit Tracker',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Build better habits',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    context.go('/profile');
                    break;
                  case 'favorites':
                    context.go('/favorites');
                    break;
                  case 'settings':
                    context.go('/settings');
                    break;
                  case 'logout':
                    ref.read(authRepositoryProvider).signOut();
                    context.go('/');
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile', 
                  child: Row(
                    children: [
                      Icon(Icons.person),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'favorites', 
                  child: Row(
                    children: [
                      Icon(Icons.favorite),
                      SizedBox(width: 8),
                      Text('Favorites'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings', 
                  child: Row(
                    children: [
                      Icon(Icons.settings),
                      SizedBox(width: 8),
                      Text('Settings'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout', 
                  child: Row(
                    children: [
                      Icon(Icons.logout),
                      SizedBox(width: 8),
                      Text('Logout'),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            tabs: const [
              Tab(icon: Icon(Icons.track_changes), text: 'Habits'),
              Tab(icon: Icon(Icons.format_quote), text: 'Quotes'),
            ],
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: Colors.grey,
          ),
        ),
        body: TabBarView(
          children: [
            _HabitsTab(uid: uid),
            const QuotesSection(),
          ],
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withValues(alpha: 0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            onPressed: () async {
              final result = await Navigator.of(context).push<Map<String, dynamic>>(
                MaterialPageRoute(
                  builder: (_) => const HabitEditorPage(),
                ),
              );
              if (result != null) {
                final habit = Habit(
                  id: '',
                  title: result['title'] as String,
                  category: result['category'] as String,
                  frequency: result['frequency'] as Frequency,
                  createdAt: result['startDate'] as DateTime? ?? DateTime.now(),
                  currentStreak: 0,
                  completionDates: [],
                  notes: result['notes'] as String?,
                );
                try {
                  await ref.read(habitRepositoryProvider).createHabit(uid, habit);
                  if (context.mounted) showSnack(context, 'Habit created successfully');
                } catch (e) {
                  if (context.mounted) showSnack(context, 'Failed to create habit: $e');
                }
              }
            },
            icon: const Icon(Icons.add_rounded, size: 24),
            label: const Text('New Habit', style: TextStyle(fontWeight: FontWeight.w600)),
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

class _HabitsTab extends ConsumerStatefulWidget {
  final String uid;
  const _HabitsTab({required this.uid});

  @override
  ConsumerState<_HabitsTab> createState() => _HabitsTabState();
}

class _HabitsTabState extends ConsumerState<_HabitsTab> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Health', 'Study', 'Fitness', 'Productivity', 'Mental Health', 'Others'];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Habit>>(
      stream: ref.read(habitRepositoryProvider).watchHabits(widget.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final allHabits = snapshot.data ?? [];
        final filteredHabits = _selectedCategory == 'All' 
            ? allHabits 
            : allHabits.where((h) => h.category == _selectedCategory).toList();
            
        return Column(
          children: [
            // Category Filter
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = category == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                      checkmarkColor: Theme.of(context).primaryColor,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // Habits List
            Expanded(
              child: filteredHabits.isEmpty
                  ? RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(habitRepositoryProvider);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Icon(
                                    Icons.track_changes,
                                    size: 64,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  _selectedCategory == 'All' 
                                      ? 'No habits yet'
                                      : 'No habits in $_selectedCategory',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _selectedCategory == 'All' 
                                      ? 'Start building better habits today!'
                                      : 'Try creating a habit in this category',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // This will trigger the FAB action
                                    Scaffold.of(context).showBottomSheet((context) => Container());
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Create Your First Habit'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Pull down to refresh',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(habitRepositoryProvider);
                      },
                      child: ListView.builder(
                        itemCount: filteredHabits.length,
                        itemBuilder: (context, index) {
                          final habit = filteredHabits[index];
                          return _HabitTile(habit: habit, uid: widget.uid);
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitTile extends ConsumerWidget {
  final Habit habit;
  final String uid;
  const _HabitTile({required this.habit, required this.uid});

  bool _isCompletedToday(Habit habit) {
    final today = dateOnly(DateTime.now());
    return habit.completionDates.any((d) => dateOnly(d) == today);
  }

  bool _canCompleteToday(Habit habit) {
    if (habit.frequency == Frequency.daily) return true;

    // For weekly habits, check if already completed this week
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return !habit.completionDates.any((d) {
      return d.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
          d.isBefore(endOfWeek.add(const Duration(days: 1)));
    });
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'health':
        return Icons.health_and_safety;
      case 'study':
        return Icons.school;
      case 'fitness':
        return Icons.fitness_center;
      case 'productivity':
        return Icons.work;
      case 'mental health':
        return Icons.psychology;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'health':
        return Colors.green;
      case 'study':
        return Colors.blue;
      case 'fitness':
        return Colors.orange;
      case 'productivity':
        return Colors.purple;
      case 'mental health':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = _isCompletedToday(habit);
    final canComplete = _canCompleteToday(habit);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: completed ? 8 : 2,
        shadowColor: completed 
            ? Theme.of(context).primaryColor.withValues(alpha: 0.3)
            : Colors.black.withValues(alpha: 0.1),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (canComplete || completed) {
              ref.read(habitRepositoryProvider)
                  .toggleCompletion(uid, habit, DateTime.now());
            }
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: completed 
                  ? LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor.withValues(alpha: 0.1),
                        Theme.of(context).primaryColor.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: completed 
                        ? LinearGradient(
                            colors: [
                              Colors.green,
                              Colors.green.shade400,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [
                              Colors.grey.shade300,
                              Colors.grey.shade200,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: completed ? [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ] : [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    completed ? Icons.check_rounded : Icons.radio_button_unchecked_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          decoration: completed ? TextDecoration.lineThrough : null,
                          color: completed ? Colors.grey : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(habit.category).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getCategoryIcon(habit.category), 
                                  size: 14, 
                                  color: _getCategoryColor(habit.category),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  habit.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getCategoryColor(habit.category),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              habit.frequency.name,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department,
                            size: 16,
                            color: habit.currentStreak > 0 ? Colors.orange : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${habit.currentStreak} ${habit.frequency.name == 'daily' ? 'days' : 'weeks'} streak',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: habit.currentStreak > 0 ? Colors.orange : Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    switch (value) {
                      case 'complete':
                        if (canComplete || completed) {
                          try {
                            await ref.read(habitRepositoryProvider)
                                .toggleCompletion(uid, habit, DateTime.now());
                            if (context.mounted) {
                              showSnack(context, completed ? 'Marked incomplete' : 'Completed!');
                            }
                          } catch (e) {
                            if (context.mounted) showSnack(context, 'Error: $e');
                          }
                        }
                        break;
                      case 'edit':
                        final result = await Navigator.of(context).push<Map<String, dynamic>>(
                          MaterialPageRoute(
                            builder: (_) => HabitEditorPage(habit: habit),
                          ),
                        );
                        if (result != null) {
                          final updated = Habit(
                            id: habit.id,
                            title: result['title'] as String,
                            category: result['category'] as String,
                            frequency: result['frequency'] as Frequency,
                            createdAt: habit.createdAt,
                            currentStreak: habit.currentStreak,
                            completionDates: habit.completionDates,
                            notes: result['notes'] as String?,
                          );
                          try {
                            await ref.read(habitRepositoryProvider).updateHabit(uid, updated);
                            if (context.mounted) showSnack(context, 'Habit updated');
                          } catch (e) {
                            if (context.mounted) showSnack(context, 'Error: $e');
                          }
                        }
                        break;
                      case 'delete':
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Delete Habit'),
                            content: Text('Are you sure you want to delete "${habit.title}"?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          try {
                            await ref.read(habitRepositoryProvider).deleteHabit(uid, habit.id);
                            if (context.mounted) showSnack(context, 'Habit deleted');
                          } catch (e) {
                            if (context.mounted) showSnack(context, 'Error: $e');
                          }
                        }
                        break;
                      case 'details':
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HabitDetailPage(habit: habit),
                          ),
                        );
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'complete',
                      child: Row(
                        children: [
                          Icon(completed ? Icons.undo : Icons.check),
                          const SizedBox(width: 8),
                          Text(completed ? 'Mark Incomplete' : 'Complete'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'details', 
                      child: Row(
                        children: [
                          Icon(Icons.info),
                          SizedBox(width: 8),
                          Text('Details'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit', 
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete', 
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}