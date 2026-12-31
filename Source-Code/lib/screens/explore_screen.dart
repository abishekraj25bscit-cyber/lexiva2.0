import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  static const List<String> _categories = [
    'Featured',
    'Productivity',
    'Focus',
    'Templates',
    'Tips',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => FilterChip(
                  label: Text(_categories[index]),
                  selected: index == 0,
                  onSelected: (_) {},
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Recommended for You',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const _ExploreCard(
              title: 'Quick Start Guide',
              subtitle: 'Get the most out of LEXIVA in 3 minutes.',
              icon: Icons.menu_book_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            const _ExploreCard(
              title: 'Focus Routines',
              subtitle: 'Build calm, repeatable daily workflows.',
              icon: Icons.self_improvement_rounded,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 12),
            const _ExploreCard(
              title: 'Smart Shortcuts',
              subtitle: 'Speed up navigation and common tasks.',
              icon: Icons.bolt_rounded,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            Text(
              'More collections coming soon.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
