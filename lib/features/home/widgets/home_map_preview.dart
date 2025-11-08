part of '../home_page.dart';

class _MapPreview extends StatefulWidget {
  const _MapPreview({
    required this.isWide,
    required this.restrooms,
    required this.highlightedIds,
    required this.selectedId,
    required this.onLocationActiveChanged,
    required this.onUserLocationChanged,
    super.key,
  });

  final bool isWide;
  final List<Restroom> restrooms;
  final Set<int> highlightedIds;
  final int? selectedId;
  final void Function(bool isActive) onLocationActiveChanged;
  final void Function(geo.LatLng? location) onUserLocationChanged;

  @override
  State<_MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends State<_MapPreview> {
  static const double _defaultZoom = 13;
  static const double _focusZoom = 15;

  late final MapController _fallbackController;
  gmaps.GoogleMapController? _googleController;
  Restroom? _pendingFocus;
  geo.LatLng? _userLocation;
  bool _isLocating = false;
  geo.LatLng? _pendingLocationFocus;
  double? _pendingLocationZoom;
  bool _locationServiceEnabled = false;
  LocationPermission? _locationPermission;
  bool _detailsSheetOpen = false;

  bool get _usesGoogleMaps =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _fallbackController = MapController();
    if (widget.selectedId != null) {
      _pendingFocus = _restroomById(widget.selectedId!);
    }
    unawaited(_refreshLocationStatus());
  }

  Future<void> _refreshLocationStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    final permission = await Geolocator.checkPermission();
    final hasPermission =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (!mounted) {
      return;
    }
    setState(() {
      _locationServiceEnabled = serviceEnabled;
      _locationPermission = permission;
      if (!(serviceEnabled && hasPermission)) {
        _userLocation = null;
      }
    });
    _notifyLocationObservers();
  }

  bool get _hasLocationPermission {
    final permission = _locationPermission;
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  void _notifyLocationObservers() {
    final isActive = _locationServiceEnabled && _hasLocationPermission;
    widget.onLocationActiveChanged(isActive);
    widget.onUserLocationChanged(isActive ? _userLocation : null);
  }

  @override
  void didUpdateWidget(covariant _MapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedId != null &&
        widget.selectedId != oldWidget.selectedId) {
      final restroom = _restroomById(widget.selectedId!);
      if (restroom != null) {
        unawaited(moveToRestroom(restroom));
      }
    }
  }

  @override
  void dispose() {
    _googleController?.dispose();
    super.dispose();
  }

  Future<void> moveToRestroom(Restroom restroom) async {
    if (!mounted || !_hasValidCoordinates(restroom)) {
      return;
    }
    _pendingFocus = restroom;
    final target = geo.LatLng(restroom.latitude, restroom.longitude);
    final moved = await _moveCameraTo(target);
    if (moved) {
      _pendingFocus = null;
    }
  }

  Future<void> _centerOnUser() async {
    if (_isLocating) {
      return;
    }

    setState(() {
      _isLocating = true;
    });

    try {
      final location = await _obtainCurrentLocation();
      if (location == null || !mounted) {
        return;
      }
      setState(() {
        _userLocation = location;
      });
      _notifyLocationObservers();
      unawaited(_refreshLocationStatus());
      await _moveCameraTo(location);
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showLocationError('Failed to obtain location: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<geo.LatLng?> _obtainCurrentLocation() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!mounted) {
      return null;
    }
    if (!isEnabled) {
      setState(() {
        _locationServiceEnabled = false;
        _userLocation = null;
      });
      _notifyLocationObservers();
      _showLocationError('Enable location services to center the map.');
      return null;
    }
    setState(() {
      _locationServiceEnabled = true;
    });
    _notifyLocationObservers();

    var permission = await Geolocator.checkPermission();
    if (!mounted) {
      return null;
    }
    setState(() {
      _locationPermission = permission;
    });
    _notifyLocationObservers();

    if (permission == LocationPermission.denied) {
      final confirmed = await _confirmLocationPermissionRequest();
      if (!confirmed) {
        if (mounted) {
          setState(() {
            _userLocation = null;
          });
        }
        _showLocationError(
          'Location permission is required to enable tracking.',
        );
        _notifyLocationObservers();
        return null;
      }
      permission = await Geolocator.requestPermission();
      if (!mounted) {
        return null;
      }
      setState(() {
        _locationPermission = permission;
      });
      _notifyLocationObservers();
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _userLocation = null;
        });
      }
      _showLocationError(
        'Location permission permanently denied. '
        'Please enable it in system settings.',
      );
      _notifyLocationObservers();
      return null;
    }

    final hasPermission =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (!hasPermission) {
      if (mounted) {
        setState(() {
          _userLocation = null;
        });
      }
      _showLocationError('Location permission denied.');
      _notifyLocationObservers();
      return null;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return geo.LatLng(position.latitude, position.longitude);
    } on Exception catch (error) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Unable to access location: $error')),
        );
      return null;
    }
  }

  Future<bool> _confirmLocationPermissionRequest() async {
    if (!mounted) {
      return false;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Enable location'),
          content: const Text(
            'We need access to your location to show toilets nearby. '
            'Allow tracking?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<bool> _moveCameraTo(
    geo.LatLng target, {
    double zoom = _focusZoom,
  }) async {
    if (!mounted) {
      return false;
    }

    if (_usesGoogleMaps) {
      final controller = _googleController;
      if (controller == null) {
        _pendingLocationFocus = target;
        _pendingLocationZoom = zoom;
        return false;
      }

      await controller.animateCamera(
        gmaps.CameraUpdate.newLatLngZoom(
          gmaps.LatLng(target.latitude, target.longitude),
          zoom,
        ),
      );
      return true;
    }

    _fallbackController.move(target, zoom);
    return true;
  }

  void _showLocationError(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleRestroomSelected(Restroom restroom) {
    unawaited(moveToRestroom(restroom));
    unawaited(_showRestroomDetails(restroom));
  }

  Future<void> _showRestroomDetails(Restroom restroom) async {
    if (!mounted || _detailsSheetOpen) {
      return;
    }

    _detailsSheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => _RestroomDetailsSheet(restroom: restroom),
    );
    _detailsSheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final mapHeight = widget.isWide ? 400.0 : 340.0;
    final locations = _validRestrooms();
    final center = _resolveCenter(locations);
    final zoom = _resolveZoom(locations);
    final shouldPromptEnable =
        !_locationServiceEnabled ||
        !_hasLocationPermission ||
        _userLocation == null;

    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'City map overview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Icon(Icons.place_outlined),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: _isLocating
                ? const SizedBox(
                    height: 36,
                    width: 36,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : OutlinedButton.icon(
                    onPressed: _centerOnUser,
                    icon: Icon(
                      shouldPromptEnable
                          ? Icons.location_searching
                          : Icons.my_location,
                    ),
                    label: Text(
                      shouldPromptEnable ? 'Enable location' : 'Center on me',
                    ),
                  ),
          ),
          if (!_locationServiceEnabled)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                onPressed: () => unawaited(Geolocator.openLocationSettings()),
                icon: const Icon(Icons.location_disabled),
                label: const Text('Turn on device location'),
              ),
            ),
          if (_locationPermission == LocationPermission.deniedForever)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                onPressed: () => unawaited(Geolocator.openAppSettings()),
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Open app settings'),
              ),
            ),
          if (shouldPromptEnable)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Enable location to let the map track your position.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            height: mapHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _buildPlatformMap(center, locations, zoom),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Showing ${locations.length} item(s) near '
            '${center.latitude.toStringAsFixed(3)}, '
            '${center.longitude.toStringAsFixed(3)}.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  List<Restroom> _validRestrooms() {
    return widget.restrooms.where(_hasValidCoordinates).toList(growable: false);
  }

  bool _hasValidCoordinates(Restroom restroom) {
    return restroom.latitude != 0 || restroom.longitude != 0;
  }

  geo.LatLng _resolveCenter(List<Restroom> locations) {
    if (locations.isEmpty) {
      return _defaultMapCenter;
    }

    final totalLat = locations.fold<double>(
      0,
      (sum, restroom) => sum + restroom.latitude,
    );
    final totalLng = locations.fold<double>(
      0,
      (sum, restroom) => sum + restroom.longitude,
    );

    return geo.LatLng(totalLat / locations.length, totalLng / locations.length);
  }

  double _resolveZoom(List<Restroom> locations) {
    if (locations.isEmpty) {
      return _defaultZoom;
    }
    if (locations.length == 1) {
      return _focusZoom;
    }

    final bounds = _calculateBounds(locations);
    if (bounds == null) {
      return _defaultZoom;
    }

    final latSpan = bounds.north - bounds.south;
    final lngSpan = bounds.east - bounds.west;
    final maxSpan = math.max(latSpan.abs(), lngSpan.abs());

    if (maxSpan > 40) return 3;
    if (maxSpan > 20) return 4;
    if (maxSpan > 10) return 5;
    if (maxSpan > 5) return 6;
    if (maxSpan > 3) return 7;
    if (maxSpan > 1.5) return 8;
    if (maxSpan > 0.75) return 9;
    if (maxSpan > 0.4) return 10;
    if (maxSpan > 0.2) return 11;
    return 12;
  }

  Widget _buildPlatformMap(
    geo.LatLng center,
    List<Restroom> locations,
    double zoom,
  ) {
    if (_usesGoogleMaps) {
      return _GooglePlatformMap(
        center: center,
        locations: locations,
        zoom: zoom,
        highlightedIds: widget.highlightedIds,
        userLocation: _userLocation,
        onMapCreated: _handleGoogleMapCreated,
        onMarkerTap: _handleRestroomSelected,
      );
    }

    return _buildFallbackMap(
      center,
      locations,
      zoom,
      userLocation: _userLocation,
    );
  }

  Widget _buildFallbackMap(
    geo.LatLng center,
    List<Restroom> locations,
    double zoom, {
    geo.LatLng? userLocation,
  }) {
    final bounds = _calculateBounds(locations);
    return FlutterMap(
      mapController: _fallbackController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        initialCameraFit: bounds == null
            ? null
            : CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(48),
              ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.my_project',
        ),
        MarkerLayer(
          markers: [
            ...locations.map(
              (restroom) => Marker(
                point: geo.LatLng(restroom.latitude, restroom.longitude),
                width: widget.highlightedIds.contains(restroom.id) ? 44 : 34,
                height: widget.highlightedIds.contains(restroom.id) ? 44 : 34,
                alignment: Alignment.center,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleRestroomSelected(restroom),
                  child: Icon(
                    widget.highlightedIds.contains(restroom.id)
                        ? Icons.location_on
                        : Icons.wc,
                    color: widget.highlightedIds.contains(restroom.id)
                        ? Colors.redAccent
                        : Colors.blueAccent,
                    size: widget.highlightedIds.contains(restroom.id) ? 34 : 28,
                  ),
                ),
              ),
            ),
            if (userLocation != null)
              Marker(
                point: userLocation,
                width: 42,
                height: 42,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.teal,
                  size: 32,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Restroom? _restroomById(int id) {
    for (final restroom in widget.restrooms) {
      if (restroom.id == id) {
        return restroom;
      }
    }
    return null;
  }

  void _handleGoogleMapCreated(gmaps.GoogleMapController controller) {
    _googleController = controller;
    if (_pendingFocus != null) {
      final focus = _pendingFocus!;
      _pendingFocus = null;
      unawaited(
        controller.animateCamera(
          gmaps.CameraUpdate.newLatLngZoom(
            gmaps.LatLng(focus.latitude, focus.longitude),
            _focusZoom,
          ),
        ),
      );
      return;
    }

    if (_pendingLocationFocus != null) {
      final target = _pendingLocationFocus!;
      final zoom = _pendingLocationZoom ?? _focusZoom;
      _pendingLocationFocus = null;
      _pendingLocationZoom = null;
      unawaited(
        controller.animateCamera(
          gmaps.CameraUpdate.newLatLngZoom(
            gmaps.LatLng(target.latitude, target.longitude),
            zoom,
          ),
        ),
      );
      return;
    }

    if (widget.selectedId != null) {
      final restroom = _restroomById(widget.selectedId!);
      if (restroom != null) {
        unawaited(
          controller.animateCamera(
            gmaps.CameraUpdate.newLatLngZoom(
              gmaps.LatLng(restroom.latitude, restroom.longitude),
              _focusZoom,
            ),
          ),
        );
      }
      return;
    }

    final bounds = _calculateGoogleBounds(widget.restrooms);
    if (bounds != null) {
      Future<void>.microtask(
        () => controller.animateCamera(
          gmaps.CameraUpdate.newLatLngBounds(bounds, 80),
        ),
      );
    }
  }

  LatLngBounds? _calculateBounds(List<Restroom> locations) {
    if (locations.length < 2) {
      return null;
    }

    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (final restroom in locations.skip(1)) {
      minLat = math.min(minLat, restroom.latitude);
      maxLat = math.max(maxLat, restroom.latitude);
      minLng = math.min(minLng, restroom.longitude);
      maxLng = math.max(maxLng, restroom.longitude);
    }

    return LatLngBounds(geo.LatLng(minLat, minLng), geo.LatLng(maxLat, maxLng));
  }

  gmaps.LatLngBounds? _calculateGoogleBounds(List<Restroom> locations) {
    if (locations.length < 2) {
      return null;
    }

    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (final restroom in locations.skip(1)) {
      minLat = math.min(minLat, restroom.latitude);
      maxLat = math.max(maxLat, restroom.latitude);
      minLng = math.min(minLng, restroom.longitude);
      maxLng = math.max(maxLng, restroom.longitude);
    }

    return gmaps.LatLngBounds(
      southwest: gmaps.LatLng(minLat, minLng),
      northeast: gmaps.LatLng(maxLat, maxLng),
    );
  }
}

class _GooglePlatformMap extends StatelessWidget {
  const _GooglePlatformMap({
    required this.center,
    required this.locations,
    required this.zoom,
    required this.highlightedIds,
    required this.onMapCreated,
    required this.onMarkerTap,
    this.userLocation,
  });

  final geo.LatLng center;
  final List<Restroom> locations;
  final double zoom;
  final Set<int> highlightedIds;
  final geo.LatLng? userLocation;
  final void Function(gmaps.GoogleMapController controller) onMapCreated;
  final void Function(Restroom restroom) onMarkerTap;

  @override
  Widget build(BuildContext context) {
    final standardIcon = gmaps.BitmapDescriptor.defaultMarkerWithHue(
      gmaps.BitmapDescriptor.hueAzure,
    );
    const highlightedIcon = gmaps.BitmapDescriptor.defaultMarker;
    final markers = locations
        .map(
          (restroom) => gmaps.Marker(
            markerId: gmaps.MarkerId(restroom.id.toString()),
            position: gmaps.LatLng(restroom.latitude, restroom.longitude),
            icon: highlightedIds.contains(restroom.id)
                ? highlightedIcon
                : standardIcon,
            onTap: () => onMarkerTap(restroom),
          ),
        )
        .toSet();
    if (userLocation != null) {
      markers.add(
        gmaps.Marker(
          markerId: const gmaps.MarkerId('user-location'),
          position: gmaps.LatLng(
            userLocation!.latitude,
            userLocation!.longitude,
          ),
          icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
            gmaps.BitmapDescriptor.hueCyan,
          ),
        ),
      );
    }

    return gmaps.GoogleMap(
      onMapCreated: onMapCreated,
      initialCameraPosition: gmaps.CameraPosition(
        target: gmaps.LatLng(center.latitude, center.longitude),
        zoom: zoom,
      ),
      markers: markers,
      myLocationButtonEnabled: false,
      myLocationEnabled: userLocation != null,
      zoomControlsEnabled: false,
      tiltGesturesEnabled: false,
      rotateGesturesEnabled: false,
    );
  }
}
