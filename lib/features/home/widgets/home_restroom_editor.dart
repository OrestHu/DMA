part of '../home_page.dart';

class _RestroomEditorSheet extends StatefulWidget {
  const _RestroomEditorSheet({required this.controller, this.initial});

  final RestroomController controller;
  final Restroom? initial;

  @override
  State<_RestroomEditorSheet> createState() => _RestroomEditorSheetState();
}

class _RestroomEditorSheetState extends State<_RestroomEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late RestroomStatus _status;
  late bool _isFavorite;
  late geo.LatLng _selectedLocation;
  bool _isSubmitting = false;
  bool _isFetchingAddress = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _addressController = TextEditingController(text: initial?.address ?? '');
    _status = initial?.status ?? RestroomStatus.open;
    _isFavorite = initial?.isFavorite ?? false;
    _selectedLocation = geo.LatLng(
      initial?.latitude ?? _defaultMapCenter.latitude,
      initial?.longitude ?? _defaultMapCenter.longitude,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (_addressController.text.trim().isEmpty) {
        unawaited(_fetchAddressFor(_selectedLocation));
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.initial != null;
    final latitudeLabel =
        'Latitude: ${_formatCoordinate(_selectedLocation.latitude)}';
    final longitudeLabel =
        'Longitude: ${_formatCoordinate(_selectedLocation.longitude)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEditing ? 'Edit restroom' : 'Add restroom',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Name',
              controller: _nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Address',
              controller: _addressController,
              readOnly: true,
              helperText:
                  'Address fills automatically from the selected map marker.',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Select a location on the map to fetch the address';
                }
                return null;
              },
              suffixIcon: _isFetchingAddress
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(latitudeLabel, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(longitudeLabel, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Tap "Select on map" to place the restroom marker.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _pickLocationOnMap,
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Select on map'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<RestroomStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: RestroomStatus.values
                  .map(
                    (status) => DropdownMenuItem<RestroomStatus>(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _status = value;
                });
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _isFavorite,
              onChanged: (value) {
                setState(() {
                  _isFavorite = value;
                });
              },
              title: const Text('Mark as favourite'),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: _isSubmitting
                  ? 'Saving...'
                  : isEditing
                  ? 'Save changes'
                  : 'Add restroom',
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLocationOnMap() async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final selected = await navigator.push<geo.LatLng>(
      MaterialPageRoute(
        builder: (_) => _LocationPickerPage(initialPosition: _selectedLocation),
      ),
    );
    if (selected == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedLocation = selected;
      _addressController.text = _formatFallbackAddress(selected);
    });
    unawaited(_fetchAddressFor(selected));
  }

  Future<void> _fetchAddressFor(geo.LatLng location) async {
    setState(() {
      _isFetchingAddress = true;
    });

    try {
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (!mounted) {
        return;
      }
      if (placemarks.isNotEmpty) {
        final formatted = _formatPlacemark(placemarks.first);
        _addressController.text = formatted;
      } else if (_addressController.text.trim().isEmpty) {
        _addressController.text = _formatFallbackAddress(location);
      }
    } on Exception {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Cannot load address for this location. '
              'Try picking a nearby point on the map.',
            ),
          ),
        );
      if (_addressController.text.trim().isEmpty) {
        _addressController.text = _formatFallbackAddress(location);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingAddress = false;
        });
      }
    }
  }

  String _formatPlacemark(Placemark placemark) {
    final segments = <String>[
      placemark.street ?? '',
      placemark.thoroughfare ?? '',
      placemark.subThoroughfare ?? '',
      if ((placemark.street ?? '').trim().isEmpty &&
          (placemark.thoroughfare ?? '').trim().isEmpty &&
          (placemark.subThoroughfare ?? '').trim().isEmpty)
        placemark.name ?? '',
      placemark.subLocality ?? '',
      placemark.locality ?? '',
      placemark.administrativeArea ?? '',
      placemark.country ?? '',
    ].where((segment) => segment.trim().isNotEmpty).toList();

    if (segments.isEmpty) {
      return 'Unknown address';
    }
    return segments.join(', ');
  }

  String _formatFallbackAddress(geo.LatLng location) {
    final lat = location.latitude.toStringAsFixed(6);
    final lng = location.longitude.toStringAsFixed(6);
    return 'Coordinates: $lat, $lng';
  }

  String _formatCoordinate(double value) {
    return value.toStringAsFixed(6);
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null) {
      return;
    }

    if (!form.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final latitude = _selectedLocation.latitude;
    final longitude = _selectedLocation.longitude;
    final addressText = _addressController.text.trim();
    final address = addressText.isEmpty ? 'Unknown address' : addressText;
    if (addressText.isEmpty) {
      _addressController.text = address;
    }

    try {
      if (widget.initial == null) {
        await widget.controller.addRestroom(
          name: _nameController.text.trim(),
          address: address,
          status: _status,
          latitude: latitude,
          longitude: longitude,
          isFavorite: _isFavorite,
        );
      } else {
        await widget.controller.updateRestroom(
          id: widget.initial!.id,
          name: _nameController.text.trim(),
          address: address,
          status: _status,
          latitude: latitude,
          longitude: longitude,
          isFavorite: _isFavorite,
        );
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
