import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/features/organizer/attendee_management/infrastructure/organizer_attendee_loader.dart';

class AttendeeListScreen extends StatefulWidget {
  final String eventId;

  const AttendeeListScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<AttendeeListScreen> createState() => _AttendeeListScreenState();
}

class _AttendeeListScreenState extends State<AttendeeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final _loader = OrganizerAttendeeLoader();

  /// Real ticket holders for this event, loaded from Firestore.
  List<Map<String, dynamic>> _attendees = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final people = await _loader.load(widget.eventId);
      if (!mounted) return;
      setState(() {
        _attendees = people
            .where((p) => !p.isCancelled)
            .map((p) => {
                  'id': p.id,
                  'name': p.name,
                  'initials': p.initials,
                  'purchaseDate': p.purchaseDateLabel,
                  'ticketType': p.ticketType.toUpperCase(),
                  'isCheckedIn': p.isCheckedIn,
                })
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load attendees. Pull down to try again.';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalTickets = _attendees.length;
    final checkedInCount =
        _attendees.where((a) => a['isCheckedIn'] == true).length;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: AppIcon(AppIcons.arrowLeft, color: colorScheme.onSurface),
        ),
        title: Text(
          'Attendee List',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            child: ElevatedButton.icon(
              onPressed: _exportList,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              icon: AppIcon(
                AppIcons.downloadSimple,
                color: colorScheme.onPrimary,
                size: 16.sp,
              ),
              label: Text(
                'Export List',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          _buildStatsHeader(context, totalTickets, checkedInCount),
          Expanded(child: _buildAttendeesList(context)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          AppIcon(
            AppIcons.search,
            color: colorScheme.onSurfaceVariant,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                hintStyle: theme.textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
                border: InputBorder.none,
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(
      BuildContext context, int totalTickets, int checkedInCount) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL TICKETS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '1,248',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1.w,
            height: 60.h,
            color: colorScheme.outline,
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHECKED IN',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '842',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: colorScheme.tertiary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendeesList(BuildContext context) {
    final theme = Theme.of(context);
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return _MessageState(
        message: _loadError!,
        actionLabel: 'Retry',
        onAction: _load,
      );
    }
    if (_attendees.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            SizedBox(height: 80.h),
            Center(
              child: Text(
                'No attendees yet.\nTickets sold for this event will appear here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    List<Map<String, dynamic>> filteredAttendees = _attendees.where((attendee) {
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        return attendee['name'].toLowerCase().contains(searchTerm);
      }
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            20.w, 20.w, 20.w, 90.h), // Added bottom padding for nav bar
        itemCount: filteredAttendees.length,
        itemBuilder: (context, index) {
          final attendee = filteredAttendees[index];
          return _buildAttendeeCard(context, attendee);
        },
      ),
    );
  }

  Widget _buildAttendeeCard(
      BuildContext context, Map<String, dynamic> attendee) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ticketTypeColor = _getTicketTypeColor(attendee['ticketType']);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          // Avatar with check-in status
          Stack(
            children: [
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      AppColors.primaryLight,
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    attendee['initials'],
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (attendee['isCheckedIn'])
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 16.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: colorScheme.tertiary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.surfaceContainerHighest,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: 16.w),

          // Attendee Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendee['name'],
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Purchased: ${attendee['purchaseDate']}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: ticketTypeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: ticketTypeColor.withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    attendee['ticketType'],
                    style: TextStyle(
                      color: ticketTypeColor,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Actions Menu
          PopupMenuButton<String>(
            icon: AppIcon(
              AppIcons.dotsThreeVertical,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 20.sp,
            ),
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.3),
              ),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    AppIcon(AppIcons.eye,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('View Profile',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 12.sp)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'checkin',
                child: Row(
                  children: [
                    AppIcon(
                      attendee['isCheckedIn']
                          ? AppIcons.checkCircle
                          : AppIcons.checkCircle,
                      color: attendee['isCheckedIn']
                          ? AppColors.success
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 16.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      attendee['isCheckedIn'] ? 'Check Out' : 'Check In',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'contact',
                child: Row(
                  children: [
                    AppIcon(AppIcons.envelopeSimple,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Send Message',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 12.sp)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'refund',
                child: Row(
                  children: [
                    AppIcon(AppIcons.prohibit,
                        color: Theme.of(context).colorScheme.error,
                        size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Issue Refund',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12.sp)),
                  ],
                ),
              ),
            ],
            onSelected: (value) => _handleAttendeeAction(value, attendee),
          ),
        ],
      ),
    );
  }

  Color _getTicketTypeColor(String ticketType) {
    switch (ticketType) {
      case 'VIP ACCESS':
        return Theme.of(context).colorScheme.primary;
      case 'GENERAL ADMISSION':
        return AppColors.primaryLight;
      case 'EARLY BIRD':
        return AppColors.success;
      default:
        return AppColors.inkSoft;
    }
  }

  void _exportList() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Export Attendee List',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface, fontSize: 16.sp),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildExportOption(context, 'CSV Format', AppIcons.table),
            SizedBox(height: 12.h),
            _buildExportOption(context, 'PDF Report', AppIcons.filePdf),
            SizedBox(height: 12.h),
            _buildExportOption(context, 'Excel Format', AppIcons.table),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOption(BuildContext context, String title, Object icon) {
    return GestureDetector(
      onTap: () {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exporting attendee list as $title...'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r)),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            AppIcon(icon,
                color: Theme.of(context).colorScheme.primary, size: 20.sp),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAttendeeAction(String action, Map<String, dynamic> attendee) {
    switch (action) {
      case 'view':
        _showAttendeeProfile(attendee);
        break;
      case 'checkin':
        _toggleCheckIn(attendee);
        break;
      case 'contact':
        _sendMessage(attendee);
        break;
      case 'refund':
        _issueRefund(attendee);
        break;
    }
  }

  void _showAttendeeProfile(Map<String, dynamic> attendee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Attendee Profile',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface, fontSize: 16.sp),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileRow(context, 'Name', attendee['name']),
            _buildProfileRow(
                context, 'Purchase Date', attendee['purchaseDate']),
            _buildProfileRow(context, 'Ticket Type', attendee['ticketType']),
            _buildProfileRow(context, 'Status',
                attendee['isCheckedIn'] ? 'Checked In' : 'Not Checked In'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'Close',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80.w,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleCheckIn(Map<String, dynamic> attendee) async {
    final newValue = !(attendee['isCheckedIn'] as bool);
    setState(() => attendee['isCheckedIn'] = newValue);
    try {
      await _loader.setCheckedIn(attendee['id'] as String, newValue);
    } catch (_) {
      // Saving failed: put the row back the way it was and say so.
      if (!mounted) return;
      setState(() => attendee['isCheckedIn'] = !newValue);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update check-in. Try again.')),
      );
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${attendee['name']} ${attendee['isCheckedIn'] ? 'checked in' : 'checked out'} successfully',
        ),
        backgroundColor:
            attendee['isCheckedIn'] ? AppColors.success : AppColors.accentDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  void _sendMessage(Map<String, dynamic> attendee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening message composer for ${attendee['name']}...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  void _issueRefund(Map<String, dynamic> attendee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Issue Refund',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface, fontSize: 16.sp),
        ),
        content: Text(
          'Are you sure you want to issue a refund to ${attendee['name']}? This action cannot be undone.',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'Cancel',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14.sp),
            ),
          ),
          TextButton(
            onPressed: () {
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Refund issued to ${attendee['name']}'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r)),
                ),
              );
            },
            child: Text(
              'Issue Refund',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.error, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered message with a retry button, used for load errors.
class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
            TextButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
