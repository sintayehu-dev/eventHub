import 'package:eventhub/core/presentation/widgets/app_back_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/widgets/spinkit_loading_widget.dart';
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64.w,
        leading: Padding(
          padding: EdgeInsets.only(left: 20.w),
          child: const Center(child: AppBackButton()),
        ),
        centerTitle: false,
        title: Text('Attendees', style: theme.textTheme.titleLarge),
        actions: [
          GestureDetector(
            onTap: _exportList,
            child: Container(
              width: 44.w,
              height: 44.w,
              margin: EdgeInsets.only(right: 20.w),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.softShadow,
              ),
              child: Center(
                child: AppIcon(AppIcons.downloadSimple,
                    color: colorScheme.onSurface, size: 20.sp),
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
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(32.r);
    OutlineInputBorder none() =>
        OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          style: theme.textTheme.bodyMedium,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by name',
            fillColor: scheme.surface,
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 6.w),
              child: AppIcon(AppIcons.search,
                  size: 20.sp, color: scheme.onSurfaceVariant),
            ),
            border: none(),
            enabledBorder: none(),
            focusedBorder: none(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader(
      BuildContext context, int totalTickets, int checkedInCount) {
    final theme = Theme.of(context);
    final progress = totalTickets == 0 ? 0.0 : checkedInCount / totalTickets;

    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$checkedInCount',
                style: theme.textTheme.displaySmall
                    ?.copyWith(color: AppColors.white, height: 1),
              ),
              SizedBox(width: 6.w),
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  'of $totalTickets checked in',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: AppColors.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendeesList(BuildContext context) {
    final theme = Theme.of(context);
    if (_isLoading) {
      return const Center(child: SpinKitLoadingWidget());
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
            20.w, 4.h, 20.w, 24.h + MediaQuery.of(context).padding.bottom),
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
    final scheme = theme.colorScheme;
    final isCheckedIn = attendee['isCheckedIn'] == true;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.fromLTRB(14.w, 14.w, 6.w, 14.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCheckedIn
                  ? AppColors.success.withValues(alpha: 0.14)
                  : scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: isCheckedIn
                ? AppIcon(AppIcons.check,
                    size: 22.sp,
                    color: AppColors.success,
                    weight: AppIconWeight.bold)
                : Text(
                    attendee['initials'],
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendee['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Purchased ${attendee['purchaseDate']}',
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        attendee['ticketType'],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      isCheckedIn ? 'Checked in' : 'Not yet',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isCheckedIn
                            ? AppColors.success
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: AppIcon(
              AppIcons.dotsThreeVertical,
              color: scheme.onSurfaceVariant,
              size: 20.sp,
            ),
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            itemBuilder: (context) => [
              _menuItem(context, 'view', AppIcons.eye, 'View profile'),
              _menuItem(
                context,
                'checkin',
                AppIcons.checkCircle,
                isCheckedIn ? 'Check out' : 'Check in',
                tint: isCheckedIn ? AppColors.success : null,
              ),
              _menuItem(context, 'contact', AppIcons.envelopeSimple,
                  'Send message'),
              _menuItem(context, 'refund', AppIcons.prohibit, 'Issue refund',
                  tint: scheme.error),
            ],
            onSelected: (value) => _handleAttendeeAction(value, attendee),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
      BuildContext context, String value, Object icon, String label,
      {Color? tint}) {
    final theme = Theme.of(context);
    final color = tint ?? theme.colorScheme.onSurface;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          AppIcon(icon, color: tint ?? theme.colorScheme.onSurfaceVariant, size: 18.sp),
          SizedBox(width: 10.w),
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: color)),
        ],
      ),
    );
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
