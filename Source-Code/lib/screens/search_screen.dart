import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum _SortOption { relevance, newest, alphabetical }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  String _query = '';
  String _selectedCategory = 'All';
  _SortOption _sortOption = _SortOption.relevance;

  final List<String> _recentSearches = [
    'Focus timer',
    'Weekly insights',
    'Smart notes',
  ];

  static const List<String> _categories = [
    'All',
    'Notes',
    'Focus',
    'Insights',
    'Templates',
  ];

  static const List<String> _suggestions = [
    'Smart notes template',
    'Deep work focus timer',
    'Weekly insights report',
    'Daily planning checklist',
    'Quick start guide',
    'Saved bookmarks',
  ];

  static const List<_SearchItem> _allItems = [
    _SearchItem(
      title: 'Smart Notes Template',
      subtitle: 'Capture structured ideas quickly',
      category: 'Notes',
      icon: Icons.edit_note_rounded,
      color: AppColors.primary,
      daysAgo: 1,
    ),
    _SearchItem(
      title: 'Deep Work Focus Timer',
      subtitle: '25-minute distraction-free sprint',
      category: 'Focus',
      icon: Icons.timer_rounded,
      color: AppColors.secondary,
      daysAgo: 2,
    ),
    _SearchItem(
      title: 'Weekly Insights Report',
      subtitle: 'Review your progress and trends',
      category: 'Insights',
      icon: Icons.insights_rounded,
      color: AppColors.accent,
      daysAgo: 0,
    ),
    _SearchItem(
      title: 'Daily Planning Checklist',
      subtitle: 'Organize top priorities each morning',
      category: 'Templates',
      icon: Icons.checklist_rounded,
      color: AppColors.success,
      daysAgo: 3,
    ),
    _SearchItem(
      title: 'Meeting Notes Layout',
      subtitle: 'Action items and summary sections',
      category: 'Notes',
      icon: Icons.description_rounded,
      color: AppColors.primaryLight,
      daysAgo: 5,
    ),
    _SearchItem(
      title: 'Evening Wind-Down Routine',
      subtitle: 'Reflect and reset for tomorrow',
      category: 'Focus',
      icon: Icons.nights_stay_rounded,
      color: AppColors.secondaryDark,
      daysAgo: 4,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    final trimmed = value.trim();
    _controller.text = trimmed;
    _controller.selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() {
      _query = trimmed;
      if (trimmed.isNotEmpty && !_recentSearches.contains(trimmed)) {
        _recentSearches.insert(0, trimmed);
        if (_recentSearches.length > 6) {
          _recentSearches.removeLast();
        }
      }
    });
  }

  List<_SearchItem> _filteredAndSortedResults() {
    final q = _query.trim().toLowerCase();

    final results = _allItems.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();

    switch (_sortOption) {
      case _SortOption.newest:
        results.sort((a, b) => a.daysAgo.compareTo(b.daysAgo));
      case _SortOption.alphabetical:
        results.sort((a, b) => a.title.compareTo(b.title));
      case _SortOption.relevance:
        if (q.isNotEmpty) {
          results.sort((a, b) {
            final aStarts = a.title.toLowerCase().startsWith(q) ? 0 : 1;
            final bStarts = b.title.toLowerCase().startsWith(q) ? 0 : 1;
            return aStarts.compareTo(bStarts);
          });
        }
    }

    return results;
  }

  String _sortLabel(_SortOption option) {
    return switch (option) {
      _SortOption.relevance => 'Relevance',
      _SortOption.newest => 'Newest',
      _SortOption.alphabetical => 'A–Z',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final q = _query.trim().toLowerCase();

    final matchingSuggestions = q.isEmpty
        ? <String>[]
        : _suggestions
            .where((s) => s.toLowerCase().contains(q) && s.toLowerCase() != q)
            .take(4)
            .toList();

    final results = _filteredAndSortedResults();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            onSubmitted: _applyQuery,
            decoration: InputDecoration(
              hintText: 'Search LEXIVA...',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // Recent searches
            if (q.isEmpty && _recentSearches.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Searches',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(_recentSearches.clear),
                    child: const Text('Clear all'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _recentSearches.map((term) {
                  return InputChip(
                    label: Text(term),
                    avatar: const Icon(Icons.history_rounded, size: 16),
                    onPressed: () => _applyQuery(term),
                    onDeleted: () =>
                        setState(() => _recentSearches.remove(term)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Live suggestions
            if (matchingSuggestions.isNotEmpty) ...[
              Text(
                'Suggestions',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              ...matchingSuggestions.map(
                (suggestion) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.north_west_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  title: Text(suggestion),
                  onTap: () => _applyQuery(suggestion),
                ),
              ),
              const Divider(height: 24),
            ],

            // Filters & Sort row
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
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
                ),
                const SizedBox(width: 8),
                PopupMenuButton<_SortOption>(
                  tooltip: 'Sort results',
                  initialValue: _sortOption,
                  onSelected: (option) => setState(() => _sortOption = option),
                  itemBuilder: (context) => _SortOption.values
                      .map(
                        (option) => PopupMenuItem(
                          value: option,
                          child: Text(_sortLabel(option)),
                        ),
                      )
                      .toList(),
                  child: Chip(
                    avatar: const Icon(Icons.sort_rounded, size: 16),
                    label: Text(_sortLabel(_sortOption)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Results header
            Text(
              '${results.length} ${results.length == 1 ? 'result' : 'results'}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No results found',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try a different keyword or filter.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              ...results.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.icon, color: item.color, size: 22),
                      ),
                      title: Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        item.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      trailing: Chip(
                        label: Text(
                          item.category,
                          style: const TextStyle(fontSize: 11),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Opening ${item.title}...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchItem {
  const _SearchItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.color,
    required this.daysAgo,
  });

  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final Color color;
  final int daysAgo;
}
