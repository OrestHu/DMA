part of '../profile_page.dart';

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile, required this.restroomState});

  final UserProfile profile;
  final RestroomState restroomState;

  @override
  Widget build(BuildContext context) {
    final restrooms = restroomState.restrooms;
    final favourites = restrooms.where((restroom) => restroom.isFavorite);
    final averageRating = restrooms.isEmpty
        ? 0.0
        : restrooms
                  .map((restroom) => restroom.rating)
                  .reduce((value, element) => value + element) /
              restrooms.length;
    final filter = restroomState.filter;
    final filterDescription = <String>[
      filter.status?.label ?? 'All statuses',
      if (filter.favoritesOnly) 'favourites only',
      'min rating ${filter.minRating.toStringAsFixed(1)}',
      if (filter.query.isEmpty)
        'no search query'
      else
        'query "${filter.query}"',
    ].join(' · ');

    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.person, size: 36, color: Colors.white),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Member since ${_formatDate(profile.memberSince)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _StatisticChip(
                icon: Icons.map_outlined,
                label: 'Tracked restrooms',
                value: '${restrooms.length}',
              ),
              _StatisticChip(
                icon: Icons.star,
                label: 'Favourites saved',
                value: '${favourites.length}',
              ),
              _StatisticChip(
                icon: Icons.bar_chart,
                label: 'Average rating',
                value: averageRating.toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Current filters: $filterDescription',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final month = months[date.month - 1];
    return '$month ${date.year}';
  }
}

class _StatisticChip extends StatelessWidget {
  const _StatisticChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: Theme.of(context).textTheme.titleMedium),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
