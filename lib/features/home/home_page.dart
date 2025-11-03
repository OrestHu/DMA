import 'package:flutter/material.dart';

import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Toilet Tracker',
      trailingAction: IconButton(
        onPressed: () => Navigator.pushNamed(context, AppRouter.profile),
        icon: const Icon(Icons.person),
        tooltip: 'Profile',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Add restroom'),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 880;
          final preview = _MapPreview(isWide: isWide);
          final list = _RecommendationList(isWide: isWide);

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: preview),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: list),
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                preview,
                const SizedBox(height: 20),
                list,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Map preview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.my_location),
                tooltip: 'Center on me',
              ),
            ],
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: isWide ? 16 / 9 : 4 / 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: const Center(
                child: Icon(
                  Icons.map_outlined,
                  size: 72,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationList extends StatelessWidget {
  const _RecommendationList({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final restrooms = [
      const _RestroomInfo(
        name: 'Central Park Restroom',
        distance: '250 m',
        rating: 4.5,
        openStatus: 'Open now',
      ),
      const _RestroomInfo(
        name: 'Union Station Facilities',
        distance: '0.7 km',
        rating: 4.2,
        openStatus: 'Closes at 23:00',
      ),
      const _RestroomInfo(
        name: 'Mall Plaza Services',
        distance: '1.1 km',
        rating: 4,
        openStatus: 'Members only',
      ),
    ];

    return PaddedCard(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 16,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Nearby restrooms',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (final restroom in restrooms) ...[
            _RestroomCard(info: restroom),
            if (restroom != restrooms.last) const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'View all',
            onPressed: () {},
            expanded: false,
          ),
        ],
      ),
    );
  }
}

class _RestroomCard extends StatelessWidget {
  const _RestroomCard({required this.info});

  final _RestroomInfo info;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.surface,
          border: Border.all(color: color.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.star, size: 18, color: color.secondary),
                Text('${info.rating}'),
                const Icon(Icons.place, size: 18),
                Text(info.distance),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              info.openStatus,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _RestroomInfo {
  const _RestroomInfo({
    required this.name,
    required this.distance,
    required this.rating,
    required this.openStatus,
  });

  final String name;
  final String distance;
  final double rating;
  final String openStatus;
}
