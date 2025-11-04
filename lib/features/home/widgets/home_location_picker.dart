part of '../home_page.dart';

class _LocationPickerPage extends StatefulWidget {
  const _LocationPickerPage({required this.initialPosition});

  final geo.LatLng initialPosition;

  @override
  State<_LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<_LocationPickerPage> {
  late geo.LatLng _position;
  late final MapController _fallbackController;
  gmaps.GoogleMapController? _googleController;

  bool get _usesGoogleMaps =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
    _fallbackController = MapController();
  }

  @override
  void dispose() {
    _googleController?.dispose();
    super.dispose();
  }

  void _updatePosition(geo.LatLng value) {
    setState(() {
      _position = value;
    });
  }

  Widget _buildMap() {
    if (_usesGoogleMaps) {
      return gmaps.GoogleMap(
        onMapCreated: (controller) => _googleController = controller,
        initialCameraPosition: gmaps.CameraPosition(
          target: gmaps.LatLng(_position.latitude, _position.longitude),
          zoom: 15,
        ),
        onTap: (tap) =>
            _updatePosition(geo.LatLng(tap.latitude, tap.longitude)),
        markers: {
          gmaps.Marker(
            markerId: const gmaps.MarkerId('selected-location'),
            position: gmaps.LatLng(_position.latitude, _position.longitude),
          ),
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        tiltGesturesEnabled: false,
        rotateGesturesEnabled: false,
      );
    }

    return FlutterMap(
      mapController: _fallbackController,
      options: MapOptions(
        initialCenter: _position,
        initialZoom: 15,
        onTap: (tapPosition, point) => _updatePosition(point),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.my_project',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _position,
              width: 40,
              height: 40,
              alignment: Alignment.center,
              child: const Icon(
                Icons.location_on,
                color: Colors.redAccent,
                size: 36,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinatesText =
        'Latitude: ${_position.latitude.toStringAsFixed(6)}\n'
        'Longitude: ${_position.longitude.toStringAsFixed(6)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Select location')),
      body: Column(
        children: [
          Expanded(child: _buildMap()),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  coordinatesText,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, _position),
                  icon: const Icon(Icons.check),
                  label: const Text('Use this location'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
