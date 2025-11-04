part of '../profile_page.dart';

class _FavoriteSection extends StatelessWidget {
  const _FavoriteSection({required this.favorites, required this.onUnfavorite});

  final List<Restroom> favorites;
  final ValueChanged<String> onUnfavorite;

  @override
  Widget build(BuildContext context) {
    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Favourite restrooms',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (favorites.isEmpty)
            Text(
              'Save a restroom from the home screen to see it here.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            ..._buildFavorites(),
        ],
      ),
    );
  }

  List<Widget> _buildFavorites() {
    final widgets = <Widget>[];
    for (final restroom in favorites) {
      widgets.add(
        _FavoriteTile(
          restroom: restroom,
          onRemove: () => onUnfavorite(restroom.id),
        ),
      );
      if (restroom != favorites.last) {
        widgets.add(const SizedBox(height: 12));
      }
    }
    return widgets;
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.restroom, required this.onRemove});

  final Restroom restroom;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.surface,
        border: Border.all(color: color.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.star, color: Colors.amber),
        title: Text(restroom.name),
        subtitle: Text(
          '${restroom.address}\n'
          '${restroom.status.label} • ${restroom.rating.toStringAsFixed(1)} ★',
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Remove from favourites',
          icon: const Icon(Icons.delete_outline),
          onPressed: onRemove,
        ),
      ),
    );
  }
}
