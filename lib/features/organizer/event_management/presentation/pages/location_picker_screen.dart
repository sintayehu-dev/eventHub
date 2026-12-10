import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:eventhub/core/presentation/widgets/app_back_button.dart';
import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/features/organizer/event_management/infrastructure/services/osm_geocoding_service.dart';

/// Full-screen OpenStreetMap picker. The pin stays in the middle of the map;
/// the organizer drags the map (or searches) until it sits on the venue.
/// Pops with a [PickedLocation] when confirmed.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// Where to start; defaults to central Addis Ababa.
  final LatLng? initial;

  static const addisAbaba = LatLng(9.0300, 38.7400);

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _geocoder = OsmGeocodingService();

  late LatLng _center = widget.initial ?? LocationPickerScreen.addisAbaba;
  String? _address;
  bool _loadingAddress = false;
  bool _searching = false;
  List<PickedLocation> _results = const [];

  Timer? _reverseDebounce;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _resolveAddress();
  }

  @override
  void dispose() {
    _reverseDebounce?.cancel();
    _searchDebounce?.cancel();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    _center = camera.center;
    if (!hasGesture) return;
    setState(() {
      _loadingAddress = true;
      _results = const [];
    });
    _reverseDebounce?.cancel();
    _reverseDebounce = Timer(const Duration(milliseconds: 700), _resolveAddress);
  }

  Future<void> _resolveAddress() async {
    final point = _center;
    if (mounted) setState(() => _loadingAddress = true);
    String? name;
    try {
      name = await _geocoder.reverse(point);
    } catch (_) {
      name = null;
    }
    // The map may have moved on while we were waiting.
    if (!mounted || point != _center) return;
    setState(() {
      _address = name;
      _loadingAddress = false;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().length < 3) {
      setState(() {
        _results = const [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 600), () async {
      List<PickedLocation> found;
      try {
        found = await _geocoder.search(value);
      } catch (_) {
        found = const [];
      }
      if (!mounted) return;
      setState(() {
        _results = found;
        _searching = false;
      });
    });
  }

  void _selectResult(PickedLocation place) {
    FocusScope.of(context).unfocus();
    _mapController.move(place.latLng, 17);
    setState(() {
      _center = place.latLng;
      _address = place.address;
      _loadingAddress = false;
      _results = const [];
      _searchController.clear();
    });
  }

  void _confirm() {
    final fallback = '${_center.latitude.toStringAsFixed(5)}, '
        '${_center.longitude.toStringAsFixed(5)}';
    Navigator.of(context).pop(
      PickedLocation(
        address: _address ?? fallback,
        latitude: _center.latitude,
        longitude: _center.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: widget.initial == null ? 13 : 16,
              minZoom: 5,
              maxZoom: 19,
              onPositionChanged: _onPositionChanged,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.ethioevent.app',
              ),
              const RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // Pin fixed at the centre; its tip marks the chosen point.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 44.w),
                child: AppIcon(
                  AppIcons.pin,
                  size: 44.w,
                  color: scheme.secondary,
                  weight: AppIconWeight.fill,
                ),
              ),
            ),
          ),

          // Search + results
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      AppBackButton(
                          onPressed: () => Navigator.of(context).pop()),
                      SizedBox(width: 12.w),
                      Expanded(child: _searchField(theme)),
                    ],
                  ),
                  if (_results.isNotEmpty || _searching)
                    _resultsCard(theme),
                ],
              ),
            ),
          ),

          // Address + confirm
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, bottomInset + 16.h),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(28.r)),
                boxShadow: [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selected venue', style: theme.textTheme.labelMedium),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      AppIcon(AppIcons.pin,
                          size: 20.w, color: scheme.secondary),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          _loadingAddress
                              ? 'Finding address…'
                              : (_address ??
                                  'No address found. You can still use this point.'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _loadingAddress
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  AppButton(
                    label: 'Confirm location',
                    icon: AppIcons.check,
                    variant: AppButtonVariant.accent,
                    onPressed: _loadingAddress ? null : _confirm,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField(ThemeData theme) {
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search venue or place',
          fillColor: scheme.surface,
          prefixIcon: AppIcon(AppIcons.search, size: 20.sp),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32.r),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _resultsCard(ThemeData theme) {
    final scheme = theme.colorScheme;
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      constraints: BoxConstraints(maxHeight: 260.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _searching && _results.isEmpty
          ? Padding(
              padding: EdgeInsets.all(18.w),
              child: Text('Searching…',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(vertical: 6.h),
              itemCount: _results.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: scheme.outlineVariant),
              itemBuilder: (context, i) {
                final place = _results[i];
                return ListTile(
                  dense: true,
                  leading: AppIcon(AppIcons.pin,
                      size: 20.w, color: scheme.secondary),
                  title: Text(
                    place.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  onTap: () => _selectResult(place),
                );
              },
            ),
    );
  }
}
