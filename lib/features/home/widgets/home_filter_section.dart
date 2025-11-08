part of '../home_page.dart';

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.controller,
    required this.state,
    required this.searchController,
    required this.userName,
    required this.userEmail,
  });

  final RestroomController controller;
  final RestroomState state;
  final TextEditingController searchController;
  final String userName;
  final String userEmail;

  @override
  Widget build(BuildContext context) {
    final enabled = state.status == RestroomViewStatus.loaded;
    final filter = state.filter;

    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Hello, $userName!',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(userEmail, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Text(
            'Browse restrooms',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: searchController,
            enabled: enabled,
            onChanged: (value) => unawaited(controller.updateSearch(value)),
            decoration: InputDecoration(
              labelText: 'Search by name or address',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: enabled
                          ? () {
                              searchController.clear();
                              unawaited(controller.updateSearch(''));
                            }
                          : null,
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Status', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: filter.status == null,
                onSelected: enabled
                    ? (_) => unawaited(controller.selectStatus(null))
                    : null,
              ),
              for (final status in RestroomStatus.values)
                ChoiceChip(
                  label: Text(status.label),
                  selected: filter.status == status,
                  onSelected: enabled
                      ? (isSelected) {
                          if (isSelected) {
                            unawaited(controller.selectStatus(status));
                          } else {
                            unawaited(controller.selectStatus(null));
                          }
                        }
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                label: const Text('Favorites'),
                avatar: const Icon(Icons.star),
                selected: filter.favoritesOnly,
                onSelected: enabled
                    ? (_) => unawaited(controller.toggleFavoritesOnly())
                    : null,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Minimum rating: ${filter.minRating.toStringAsFixed(1)}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  SizedBox(
                    width: 160,
                    child: Slider(
                      max: 5,
                      divisions: 5,
                      label: filter.minRating.toStringAsFixed(1),
                      value: filter.minRating.clamp(0, 5).toDouble(),
                      onChanged: enabled
                          ? (value) =>
                                unawaited(controller.updateMinRating(value))
                          : null,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: enabled
                    ? () => unawaited(controller.clearFilters())
                    : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset filters'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _FilterSummary(state: state),
        ],
      ),
    );
  }
}

class _FilterSummary extends StatelessWidget {
  const _FilterSummary({required this.state});

  final RestroomState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != RestroomViewStatus.loaded) {
      return const SizedBox.shrink();
    }

    final filter = state.filter;
    final results = state.filteredRestrooms.length;
    final total = state.restrooms.length;

    return Text(
      'Showing $results of $total restrooms · '
      'Favorites saved: ${state.favoritesCount} · '
      'Status: ${filter.status?.label ?? 'All'}',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}
