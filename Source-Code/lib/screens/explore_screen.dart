import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import 'explore_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategory = 'All';
  final Set<String> _bookmarkedTitles = <String>{};

  static const List<String> _categories = [
    'All',
    'Productivity',
    'Focus',
    'Insights',
    'Templates',
  ];

  static const List<ExploreItem> _items = [
    ExploreItem(
      title: 'Quick Start Guide',
      subtitle: 'Master LEXIVA essentials in 3 minutes.',
      description:
          'Learn how to organize your workspace, use quick navigation, and customize light and dark Material 3 themes for effortless daily flow.',
      category: 'Productivity',
      readTime: '3 min read',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
      highlights: [
        'Set up your daily dashboard layout',
        'Use live search and category filters',
        'Personalize appearance and notifications',
      ],
    ),
    ExploreItem(
      title: 'Focus Routines',
      subtitle: 'Build calm, repeatable deep-work sessions.',
      description:
          'Pair structured 25-minute focus sprints with short recovery breaks to stay energized and finish your most important priorities without burnout.',
      category: 'Focus',
      readTime: '5 min read',
      icon: Icons.self_improvement_rounded,
      color: AppColors.secondary,
      highlights: [
        '25/5 focus sprint rhythm',
        'Distraction-free check-in prompts',
        'Evening wind-down reflection',
      ],
    ),
    ExploreItem(
      title: 'Weekly Insights',
      subtitle: 'Track momentum and spot your best habits.',
      description:
          'Review clear visual summaries of your completed tasks, active streaks, and peak productivity hours so you can plan smarter each week.',
      category: 'Insights',
      readTime: '4 min read',
      icon: Icons.insights_rounded,
      color: AppColors.accent,
      highlights: [
        'Completion rate trends',
        'Most productive days at a glance',
        'Actionable weekly suggestions',
      ],
    ),
    ExploreItem(
      title: 'Smart Shortcuts',
      subtitle: 'Speed up navigation and common templates.',
      description:
          'Reuse clean templates for meeting notes, daily planning, and project checklists to spend less time formatting and more time creating.',
      category: 'Templates',
      readTime: '2 min read',
      icon: Icons.bolt_rounded,
      color: AppColors.success,
      highlights: [
        'Daily planning checklist',
        'Meeting notes summary layout',
        'One-tap goal tracker',
      ],
    ),
  ];

  void _openDetail(ExploreItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ExploreDetailScreen(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final filteredItems = _selectedCategory == 'All'
        ? _items
        : _items
            .where((item) => item.category == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.search),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Featured spotlight banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isDark
                    ? AppColors.heroGradientDark
                    : AppColors.brandGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FEATURED',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Discover your best workflow',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => _openDetail(_items.first),
                    child: const Text('Open Guide'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Category filter chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Section header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedCategory == 'All'
                      ? 'Recommended for You'
                      : _selectedCategory,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${filteredItems.length} items',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Interactive cards
            ...filteredItems.map((item) {
              final isSaved = _bookmarkedTitles.contains(item.title);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openDetail(item),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              item.icon,
                              color: item.color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${item.category} • ${item.readTime}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: item.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: isSaved ? 'Remove bookmark' : 'Bookmark',
                            icon: Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_outline_rounded,
                              color: isSaved
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                            onPressed: () {
                              setState(() {
                                if (isSaved) {
                                  _bookmarkedTitles.remove(item.title);
                                } else {
                                  _bookmarkedTitles.add(item.title);
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
