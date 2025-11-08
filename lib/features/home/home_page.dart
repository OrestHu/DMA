import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart' as geo;
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/app_text_field.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';
import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/features/auth/state/auth_controller.dart';
import 'package:my_project/features/home/state/restroom_controller.dart';
import 'package:provider/provider.dart';

part 'widgets/home_location_picker.dart';
part 'widgets/home_content.dart';
part 'widgets/home_filter_section.dart';
part 'widgets/home_map_preview.dart';
part 'widgets/home_recommendation_list.dart';
part 'widgets/home_restroom_editor.dart';
part 'widgets/home_restroom_details.dart';

const geo.LatLng _defaultMapCenter = geo.LatLng(49.839683, 24.029717);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  final GlobalKey<_MapPreviewState> _mapKey = GlobalKey<_MapPreviewState>();
  int? _selectedRestroomId;
  geo.LatLng? _userLocation;
  bool _isLocationActive = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncSearchField(RestroomState state) {
    if (state.status != RestroomViewStatus.loaded) {
      return;
    }

    final current = state.filter.query;
    if (_searchController.text != current) {
      _searchController.value = TextEditingValue(
        text: current,
        selection: TextSelection.collapsed(offset: current.length),
      );
    }
  }

  bool _locationsEqual(geo.LatLng? a, geo.LatLng? b) {
    if (identical(a, b)) {
      return true;
    }
    if (a == null || b == null) {
      return false;
    }
    return (a.latitude - b.latitude).abs() < 1e-6 &&
        (a.longitude - b.longitude).abs() < 1e-6;
  }

  void _handleLocationActiveChanged(bool isActive) {
    if (_isLocationActive == isActive) {
      return;
    }
    setState(() {
      _isLocationActive = isActive;
      if (!isActive) {
        _userLocation = null;
      }
    });
    if (!mounted) {
      return;
    }
    context.read<RestroomController>().updateUserLocation(
      isActive ? _userLocation : null,
    );
  }

  void _handleUserLocationChanged(geo.LatLng? location) {
    if (_locationsEqual(_userLocation, location)) {
      return;
    }
    setState(() {
      _userLocation = location;
    });
    if (!mounted) {
      return;
    }
    context.read<RestroomController>().updateUserLocation(location);
  }

  Future<bool> _ensureAuthenticated({required String actionDescription}) async {
    final authState = context.read<AuthController>().state;
    final isAuthenticated =
        authState.status == AuthStatus.authenticated &&
        authState.profile != null;
    if (isAuthenticated) {
      return true;
    }

    if (!mounted) {
      return false;
    }

    final shouldLogin =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Log in required'),
              content: Text('Log in to $actionDescription.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Not now'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Log in'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldLogin) {
      _showAuthReminder(actionDescription);
      return false;
    }

    if (!mounted) {
      return false;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final loggedIn =
        await navigator.pushNamed<bool>(AppRouter.login) ?? false;

    if (!mounted) {
      return false;
    }

    if (loggedIn ||
        context.read<AuthController>().state.status ==
            AuthStatus.authenticated) {
      return true;
    }

    _showAuthReminder(actionDescription);
    return false;
  }

  void _showAuthReminder(String actionDescription) {
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Log in to $actionDescription.')));
  }

  Future<void> _openRestroomEditor({Restroom? restroom}) async {
    final actionDescription = restroom == null
        ? 'add restrooms'
        : 'edit restrooms';
    if (!await _ensureAuthenticated(actionDescription: actionDescription)) {
      return;
    }
    if (!mounted) {
      return;
    }
    final controller = context.read<RestroomController>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _RestroomEditorSheet(
            controller: controller,
            initial: restroom,
          ),
        );
      },
    );

    if (!mounted || result != true) {
      return;
    }

    final message = restroom == null ? 'Restroom added.' : 'Restroom updated.';
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _focusRestroom(Restroom restroom, {required bool isWide}) async {
    setState(() {
      _selectedRestroomId = restroom.id;
    });

    if (!isWide) {
      final context = _mapKey.currentContext;
      if (context != null) {
        await Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    }

    final mapState = _mapKey.currentState;
    if (mapState != null) {
      await mapState.moveToRestroom(restroom);
    }
  }

  void _createRestroom() {
    unawaited(_openRestroomEditor());
  }

  Future<void> _editRestroom(Restroom restroom) {
    return _openRestroomEditor(restroom: restroom);
  }

  Future<void> _confirmDelete(Restroom restroom) async {
    if (!await _ensureAuthenticated(actionDescription: 'delete restrooms')) {
      return;
    }
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final controller = context.read<RestroomController>();
    final shouldDelete =
        await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Delete restroom'),
              content: Text(
                'Are you sure you want to remove "${restroom.name}"?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) {
      return;
    }

    await controller.deleteRestroom(restroom.id);
    if (!mounted) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('"${restroom.name}" removed.')));
  }

  Future<void> _handleToggleFavorite(
    RestroomController controller,
    Restroom restroom,
  ) async {
    if (!await _ensureAuthenticated(actionDescription: 'manage favourites')) {
      return;
    }
    await controller.toggleFavorite(restroom.id);
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthController>().state;
    final userName = authState.profile?.name ?? 'Explorer';
    final userEmail = authState.profile?.email ?? 'guest@toilet-tracker.app';

    return AppPageLayout(
      title: 'Toilet Tracker',
      trailingAction: IconButton(
        onPressed: () => Navigator.pushNamed(context, AppRouter.profile),
        icon: const Icon(Icons.person),
        tooltip: 'Profile',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRestroom,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Add restroom'),
      ),
      child: Consumer<RestroomController>(
        builder: (context, controller, _) {
          final state = controller.state;
          _syncSearchField(state);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;
              final Set<int> highlightedIds = state.filteredRestrooms
                  .map((restroom) => restroom.id)
                  .toSet();
              if (_selectedRestroomId != null) {
                highlightedIds.add(_selectedRestroomId!);
              }
              final filterSection = _FilterSection(
                controller: controller,
                state: state,
                searchController: _searchController,
                userName: userName,
                userEmail: userEmail,
              );
              final content = _HomeContent(
                mapKey: _mapKey,
                highlightedIds: highlightedIds,
                selectedRestroomId: _selectedRestroomId,
                controller: controller,
                state: state,
                isWide: isWide,
                onEdit: _editRestroom,
                onDelete: _confirmDelete,
                onShowOnMap: (restroom) =>
                    _focusRestroom(restroom, isWide: isWide),
                userLocation: _userLocation,
                locationActive: _isLocationActive,
                onLocationActiveChanged: _handleLocationActiveChanged,
                onUserLocationChanged: _handleUserLocationChanged,
                onToggleFavorite: (restroom) =>
                    _handleToggleFavorite(controller, restroom),
              );

              if (isWide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    filterSection,
                    const SizedBox(height: 20),
                    content,
                  ],
                );
              }

              return SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    filterSection,
                    const SizedBox(height: 20),
                    content,
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
