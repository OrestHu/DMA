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
  late final TextEditingController _ratingController;
  late RestroomStatus _status;
  late bool _isFavorite;
  late geo.LatLng _selectedLocation;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _addressController = TextEditingController(text: initial?.address ?? '');
    _ratingController = TextEditingController(
      text: initial?.rating.toStringAsFixed(1) ?? '4.5',
    );
    _status = initial?.status ?? RestroomStatus.open;
    _isFavorite = initial?.isFavorite ?? false;
    _selectedLocation = geo.LatLng(
      initial?.latitude ?? _defaultMapCenter.latitude,
      initial?.longitude ?? _defaultMapCenter.longitude,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _ratingController.dispose();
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
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Address is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Rating (0-5)',
              controller: _ratingController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                final input = value?.replaceAll(',', '.') ?? '';
                final rating = double.tryParse(input);
                if (rating == null || rating < 0 || rating > 5) {
                  return 'Rating must be between 0 and 5';
                }
                return null;
              },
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
    });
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

    final rating = double.parse(_ratingController.text.replaceAll(',', '.'));
    final latitude = _selectedLocation.latitude;
    final longitude = _selectedLocation.longitude;

    try {
      if (widget.initial == null) {
        await widget.controller.addRestroom(
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          rating: rating,
          status: _status,
          latitude: latitude,
          longitude: longitude,
          isFavorite: _isFavorite,
        );
      } else {
        await widget.controller.updateRestroom(
          id: widget.initial!.id,
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          rating: rating,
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
