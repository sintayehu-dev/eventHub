import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:eventhub/core/presentation/widgets/form_section.dart';

class EventLocationDateTimeSection extends StatelessWidget {
  final TextEditingController locationController;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final VoidCallback onSelectDate;
  final VoidCallback onSelectTime;
  final String? dateTimeError;

  /// Opens the map picker.
  final VoidCallback onPickOnMap;

  /// The venue chosen on the map, if any.
  final LatLng? pickedPoint;

  const EventLocationDateTimeSection({
    super.key,
    required this.locationController,
    required this.selectedDate,
    required this.selectedTime,
    required this.onSelectDate,
    required this.onSelectTime,
    required this.onPickOnMap,
    this.pickedPoint,
    this.dateTimeError,
  });


  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormSection(
      title: 'When & where',
      subtitle: 'Date, time and venue',
      icon: AppIcons.pin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Venue'),
          _MapPreview(point: pickedPoint, onTap: onPickOnMap),
          SizedBox(height: 12.h),
          TextFormField(
            controller: locationController,
            style: theme.textTheme.bodyLarge,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              hintText: 'Venue name or address',
              prefixIcon: AppIcon(AppIcons.pin, size: 20.sp),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Choose the venue on the map or type its address';
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
          const FieldLabel('Date & time'),
          Row(
            children: [
              Expanded(
                child: _PickerTile(
                  icon: AppIcons.calendar,
                  placeholder: 'Select date',
                  value: selectedDate == null
                      ? null
                      : '${_months[selectedDate!.month - 1]} ${selectedDate!.day}, ${selectedDate!.year}',
                  onTap: onSelectDate,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _PickerTile(
                  icon: AppIcons.clock,
                  placeholder: 'Select time',
                  value: selectedTime?.format(context),
                  onTap: onSelectTime,
                ),
              ),
            ],
          ),
          if (dateTimeError != null) ...[
            SizedBox(height: 8.h),
            Text(
              dateTimeError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.placeholder,
    required this.value,
    required this.onTap,
  });

  final Object icon;
  final String placeholder;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filled = value != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: filled
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            AppIcon(icon,
                size: 18.sp,
                color: filled ? scheme.primary : scheme.onSurfaceVariant),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                value ?? placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: filled ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tap-to-open map tile: a small live map once a venue is picked, otherwise an
/// invitation to pick one.
class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.point, required this.onTap});

  final LatLng? point;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = point;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: SizedBox(
          height: 150.h,
          width: double.infinity,
          child: picked == null
              ? Container(
                  color: scheme.surfaceContainerHighest,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIcon(AppIcons.pin,
                              size: 24.w, color: scheme.primary),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text('Choose venue on map',
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: scheme.primary)),
                      SizedBox(height: 2.h),
                      Text('Search or drop a pin',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    IgnorePointer(
                      child: FlutterMap(
                        // Rebuild so the preview recentres on a new venue.
                        key: ValueKey(picked),
                        options: MapOptions(
                          initialCenter: picked,
                          initialZoom: 16,
                          interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.ethioevent.app',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: picked,
                                width: 40.w,
                                height: 40.w,
                                alignment: Alignment.topCenter,
                                child: AppIcon(
                                  AppIcons.pin,
                                  size: 40.w,
                                  color: scheme.secondary,
                                  weight: AppIconWeight.fill,
                                ),
                              ),
                            ],
                          ),
                          const RichAttributionWidget(
                            alignment: AttributionAlignment.bottomLeft,
                            attributions: [
                              TextSourceAttribution(
                                  '© OpenStreetMap contributors'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 10.w,
                      top: 10.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Text('Change',
                            style: theme.textTheme.labelMedium
                                ?.copyWith(color: scheme.primary)),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
