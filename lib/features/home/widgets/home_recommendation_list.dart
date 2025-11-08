part of '../home_page.dart';

class _RecommendationList extends StatelessWidget {
  const _RecommendationList({
    required this.controller,
    required this.state,
    required this.onEdit,
    required this.onDelete,
    required this.onShowOnMap,
    required this.selectedRestroomId,
    required this.userLocation,
    required this.locationActive,
    required this.onToggleFavorite,
  });

  static const double _nearbyRadiusMeters = 500;

  final RestroomController controller;
  final RestroomState state;
  final Future<void> Function(Restroom restroom) onEdit;
  final Future<void> Function(Restroom restroom) onDelete;
  final void Function(Restroom restroom) onShowOnMap;
  final int? selectedRestroomId;
  final geo.LatLng? userLocation;
  final bool locationActive;
  final Future<void> Function(Restroom restroom) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return PaddedCard(
      child: switch (state.status) {
        RestroomViewStatus.loading => const SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
        RestroomViewStatus.failure => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            state.errorMessage ?? 'Failed to load restrooms.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        RestroomViewStatus.loaded => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nearby restrooms (≤500 m)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (!state.hasResults)
              _buildInfoMessage(
                context,
                'No restrooms match your filters yet.',
                icon: Icons.filter_alt_off_outlined,
              )
            else if (!locationActive)
              _buildInfoMessage(
                context,
                'Enable location to see restrooms within 500 m of you.',
                icon: Icons.location_off_outlined,
              )
            else if (userLocation == null)
              const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            else
              ..._buildNearbyRestrooms(
                context: context,
                state: state,
                userLocation: userLocation!,
                onEdit: onEdit,
                onDelete: onDelete,
                onShowOnMap: onShowOnMap,
                onToggleFavorite: onToggleFavorite,
              ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(controller.refresh()),
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
            ),
          ],
        ),
      },
    );
  }

  List<Widget> _buildNearbyRestrooms({
    required BuildContext context,
    required RestroomState state,
    required geo.LatLng userLocation,
    required Future<void> Function(Restroom restroom) onEdit,
    required Future<void> Function(Restroom restroom) onDelete,
    required void Function(Restroom restroom) onShowOnMap,
    required Future<void> Function(Restroom restroom) onToggleFavorite,
  }) {
    final nearby = _nearbyRestrooms(state, userLocation);
    if (nearby.isEmpty) {
      return [
        _buildInfoMessage(
          context,
          'No restrooms within ${_nearbyRadiusMeters.toStringAsFixed(0)} m.',
          icon: Icons.place_outlined,
        ),
      ];
    }

    final items = <Widget>[];
    for (var index = 0; index < nearby.length; index++) {
      final entry = nearby[index];
      final restroom = entry.restroom;
      items.add(
        _RestroomCard(
          restroom: restroom,
          onToggleFavorite: () => unawaited(onToggleFavorite(restroom)),
          onEdit: () => onEdit(restroom),
          onDelete: () => onDelete(restroom),
          onShowOnMap: () => onShowOnMap(restroom),
          isHighlighted: restroom.id == selectedRestroomId,
          distanceOverrideMeters: entry.distance,
        ),
      );
      if (index != nearby.length - 1) {
        items.add(const SizedBox(height: 12));
      }
    }
    return items;
  }

  List<({Restroom restroom, double distance})> _nearbyRestrooms(
    RestroomState state,
    geo.LatLng userLocation,
  ) {
    const distanceCalculator = geo.Distance();
    final results = <({Restroom restroom, double distance})>[];

    for (final restroom in state.filteredRestrooms) {
      if (restroom.latitude == 0 && restroom.longitude == 0) {
        continue;
      }
      final distance = distanceCalculator.as(
        geo.LengthUnit.Meter,
        geo.LatLng(restroom.latitude, restroom.longitude),
        userLocation,
      );
      if (!distance.isFinite || distance > _nearbyRadiusMeters) {
        continue;
      }
      results.add((restroom: restroom, distance: distance));
    }

    results.sort((a, b) => a.distance.compareTo(b.distance));
    return results;
  }

  Widget _buildInfoMessage(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _RestroomCard extends StatelessWidget {
  const _RestroomCard({
    required this.restroom,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
    required this.onShowOnMap,
    required this.isHighlighted,
    this.distanceOverrideMeters,
  });

  final Restroom restroom;
  final VoidCallback onToggleFavorite;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;
  final VoidCallback onShowOnMap;
  final bool isHighlighted;
  final double? distanceOverrideMeters;

  String get _distanceText {
    final override = distanceOverrideMeters;
    if (override == null) {
      return restroom.distanceLabel;
    }
    if (override >= 1000) {
      return '${(override / 1000).toStringAsFixed(1)} km';
    }
    return '${override.toStringAsFixed(0)} m';
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onShowOnMap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.surface,
          border: Border.all(
            color: isHighlighted ? color.primary : color.outlineVariant,
            width: isHighlighted ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    restroom.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: restroom.isFavorite
                      ? 'Remove from favourites'
                      : 'Save to favourites',
                  icon: Icon(
                    restroom.isFavorite ? Icons.star : Icons.star_border,
                  ),
                  color: restroom.isFavorite
                      ? color.secondary
                      : color.onSurfaceVariant,
                  onPressed: onToggleFavorite,
                ),
                PopupMenuButton<_RestroomAction>(
                  tooltip: 'More actions',
                  onSelected: (action) {
                    switch (action) {
                      case _RestroomAction.edit:
                        unawaited(onEdit());
                        break;
                      case _RestroomAction.delete:
                        unawaited(onDelete());
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<_RestroomAction>(
                      value: _RestroomAction.edit,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                      ),
                    ),
                    PopupMenuItem<_RestroomAction>(
                      value: _RestroomAction.delete,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.delete_outline),
                        title: Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.star, size: 18),
                Text(restroom.rating.toStringAsFixed(1)),
                const Icon(Icons.place, size: 18),
                Text(_distanceText),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              restroom.status.label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              restroom.address,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum _RestroomAction { edit, delete }
