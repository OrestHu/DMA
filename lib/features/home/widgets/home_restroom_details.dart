part of '../home_page.dart';

class _RestroomDetailsSheet extends StatefulWidget {
  const _RestroomDetailsSheet({required this.restroom});

  final Restroom restroom;

  @override
  State<_RestroomDetailsSheet> createState() => _RestroomDetailsSheetState();
}

class _RestroomDetailsSheetState extends State<_RestroomDetailsSheet> {
  double? _draftRating;
  bool _isSubmitting = false;

  Restroom _resolveRestroom(RestroomController controller) {
    final state = controller.state;
    if (state.status != RestroomViewStatus.loaded) {
      return widget.restroom;
    }
    for (final restroom in state.restrooms) {
      if (restroom.id == widget.restroom.id) {
        return restroom;
      }
    }
    return widget.restroom;
  }

  double _currentSliderValue(Restroom restroom) {
    final rating = _draftRating ?? restroom.rating;
    if (rating >= 1 && rating <= 5) {
      return rating;
    }
    return _draftRating ?? 3;
  }

  String _ratingLabel(Restroom restroom) {
    if (restroom.rating <= 0) {
      return 'Not rated yet';
    }
    return '${restroom.rating.toStringAsFixed(1)} / 5.0';
  }

  Future<void> _submitRating(
    RestroomController controller,
    double value,
  ) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await controller.rateRestroom(
        restroomId: widget.restroom.id,
        value: value,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _draftRating = null;
      });
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Rating saved successfully')),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RestroomController>();
    final restroom = _resolveRestroom(controller);
    final theme = Theme.of(context);
    final sliderValue = _currentSliderValue(restroom);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(restroom.name, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            _RestroomInfoItem(
              icon: Icons.place_outlined,
              label: 'Address',
              value: restroom.address,
            ),
            _RestroomInfoItem(
              icon: Icons.star_rate_rounded,
              label: 'Rating',
              value: _ratingLabel(restroom),
            ),
            _RestroomInfoItem(
              icon: Icons.access_time,
              label: 'Status',
              value: restroom.status.label,
            ),
            _RestroomInfoItem(
              icon: Icons.directions_walk,
              label: 'Distance',
              value: restroom.distanceLabel,
            ),
            if (restroom.isFavorite)
              const _RestroomInfoItem(
                icon: Icons.favorite,
                label: 'Favourite',
                value: 'Marked as favourite',
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rate this restroom',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    min: 1,
                    max: 5,
                    divisions: 8,
                    label: sliderValue.toStringAsFixed(1),
                    value: sliderValue,
                    onChanged: _isSubmitting
                        ? null
                        : (value) {
                            setState(() {
                              _draftRating = value;
                            });
                          },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () => _submitRating(controller, sliderValue),
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        _isSubmitting ? 'Saving...' : 'Submit rating',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RestroomInfoItem extends StatelessWidget {
  const _RestroomInfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
