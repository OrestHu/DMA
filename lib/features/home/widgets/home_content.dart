part of '../home_page.dart';

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.mapKey,
    required this.highlightedIds,
    required this.selectedRestroomId,
    required this.controller,
    required this.state,
    required this.isWide,
    required this.onEdit,
    required this.onDelete,
    required this.onShowOnMap,
    required this.userLocation,
    required this.locationActive,
    required this.onLocationActiveChanged,
    required this.onUserLocationChanged,
    required this.onToggleFavorite,
  });

  final GlobalKey<_MapPreviewState> mapKey;
  final Set<int> highlightedIds;
  final int? selectedRestroomId;
  final RestroomController controller;
  final RestroomState state;
  final bool isWide;
  final Future<void> Function(Restroom restroom) onEdit;
  final Future<void> Function(Restroom restroom) onDelete;
  final void Function(Restroom restroom) onShowOnMap;
  final geo.LatLng? userLocation;
  final bool locationActive;
  final void Function(bool isActive) onLocationActiveChanged;
  final void Function(geo.LatLng? location) onUserLocationChanged;
  final Future<void> Function(Restroom restroom) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final preview = _MapPreview(
      key: mapKey,
      isWide: isWide,
      restrooms: state.restrooms,
      highlightedIds: highlightedIds,
      selectedId: selectedRestroomId,
      onLocationActiveChanged: onLocationActiveChanged,
      onUserLocationChanged: onUserLocationChanged,
    );
    final list = _RecommendationList(
      controller: controller,
      state: state,
      onEdit: onEdit,
      onDelete: onDelete,
      selectedRestroomId: selectedRestroomId,
      onShowOnMap: onShowOnMap,
      userLocation: userLocation,
      locationActive: locationActive,
      onToggleFavorite: onToggleFavorite,
    );

    if (isWide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 5, child: preview),
            const SizedBox(width: 20),
            Expanded(flex: 3, child: list),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [preview, const SizedBox(height: 16), list],
    );
  }
}
