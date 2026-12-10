import 'package:eventhub/core/presentation/widgets/app_back_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/widgets/spinkit_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/features/organizer/attendee_management/infrastructure/organizer_attendee_loader.dart';

class EventAttendeesScreen extends StatefulWidget {
  final String eventId;

  const EventAttendeesScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<EventAttendeesScreen> createState() => _EventAttendeesScreenState();
}

class _EventAttendeesScreenState extends State<EventAttendeesScreen> {
  String _selectedFilter = 'All';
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
                  'email': p.email,
                  'ticketType': p.ticketType,
                  'purchaseDate': p.purchaseDateLabel,
                  'status': p.isPending ? 'Pending' : 'Confirmed',
                  'avatar': p.initials,
                  'phone': p.phone,
                })
            .toList();
        // Drop a type filter that no longer exists after a refresh.
        final types = _attendees.map((a) => a['ticketType'] as String).toSet();
        if (_selectedFilter != 'All' &&
            _selectedFilter != 'Confirmed' &&
            _selectedFilter != 'Pending' &&
            !types.contains(_selectedFilter)) {
          _selectedFilter = 'All';
        }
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
        title: Text('Event attendees', style: theme.textTheme.titleLarge),
        actions: [
          GestureDetector(
            onTap: _exportAttendeeList,
            child: Container(
              width: 44.w,
              height: 44.w,
              margin: EdgeInsets.only(right: 10.w),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.softShadow,
              ),
              child: Center(
                child: AppIcon(AppIcons.downloadSimple, color: colorScheme.onSurface, size: 20.sp),
              ),
            ),
          ),
          GestureDetector(
            onTap: _showMoreOptions,
            child: Container(
              width: 44.w,
              height: 44.w,
              margin: EdgeInsets.only(right: 10.w),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.softShadow,
              ),
              child: Center(
                child: AppIcon(AppIcons.dotsThreeVertical, color: colorScheme.onSurface, size: 20.sp),
              ),
            ),
          ),
          SizedBox(width: 10.w),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(context),
          _buildSearchAndFilter(context),
          Expanded(child: _buildAttendeesList(context)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final confirmedCount =
        _attendees.where((a) => a['status'] == 'Confirmed').length;
    final pendingCount =
        _attendees.where((a) => a['status'] == 'Pending').length;

    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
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
      child: Row(
        children: [
          _statTile(theme, 'Tickets', '${_attendees.length}', highlight: true),
          _divider(),
          _statTile(theme, 'Confirmed', '$confirmedCount'),
          _divider(),
          _statTile(theme, 'Pending', '$pendingCount'),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 40.h,
        color: AppColors.white.withValues(alpha: 0.18),
      );

  Widget _statTile(ThemeData theme, String label, String value,
      {bool highlight = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: highlight ? AppColors.accent : AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          // Search Bar
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32.r),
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
                hintText: 'Search name or email',
                fillColor: colorScheme.surface,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: AppIcon(AppIcons.search,
                      size: 20.sp, color: colorScheme.onSurfaceVariant),
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32.r),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32.r),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32.r),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(context, 'All'),
                SizedBox(width: 8.w),
                _buildFilterChip(context, 'Confirmed'),
                SizedBox(width: 8.w),
                _buildFilterChip(context, 'Pending'),
                SizedBox(width: 8.w),
                // One chip per ticket type actually sold for this event.
                for (final type in _ticketTypes) ...[
                  SizedBox(width: 8.w),
                  _buildFilterChip(context, type),
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  List<String> get _ticketTypes {
    final types = _attendees
        .map((a) => a['ticketType'] as String)
        .toSet()
        .toList()
      ..sort();
    return types;
  }

  Widget _buildFilterChip(BuildContext context, String label) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildAttendeesList(BuildContext context) {
    final theme = Theme.of(context);
    if (_isLoading) {
      return const Center(child: SpinKitLoadingWidget());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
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
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        if (!attendee['name'].toLowerCase().contains(searchTerm) &&
            !attendee['email'].toLowerCase().contains(searchTerm)) {
          return false;
        }
      }

      // Status/Type filter
      if (_selectedFilter != 'All') {
        if (_selectedFilter == 'Confirmed' || _selectedFilter == 'Pending') {
          return attendee['status'] == _selectedFilter;
        } else {
          return attendee['ticketType'] == _selectedFilter;
        }
      }

      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            20.w, 0, 20.w, 24.h + MediaQuery.of(context).padding.bottom),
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
    final confirmed = attendee['status'] == 'Confirmed';
    final statusColor = confirmed ? AppColors.success : AppColors.accentDark;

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
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              attendee['avatar'],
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
                  attendee['email'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          attendee['ticketType'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: scheme.primary),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        attendee['status'],
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: statusColor),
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
              _menuItem(context, 'view', AppIcons.eye, 'View details'),
              _menuItem(
                  context, 'contact', AppIcons.envelopeSimple, 'Contact'),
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
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          AppIcon(icon,
              color: tint ?? theme.colorScheme.onSurfaceVariant, size: 18.sp),
          SizedBox(width: 10.w),
          Text(label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: tint ?? theme.colorScheme.onSurface)),
        ],
      ),
    );
  }

  void _exportAttendeeList() {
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

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            _buildBottomSheetOption(
              context,
              'Send Bulk Email',
              AppIcons.envelopeSimple,
              () => _sendBulkEmail(),
            ),
            _buildBottomSheetOption(
              context,
              'Check-in All',
              AppIcons.checkCircle,
              () => _checkInAll(),
            ),
            _buildBottomSheetOption(
              context,
              'Event Statistics',
              AppIcons.chartLineUp,
              () => _showEventStats(),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption(
      BuildContext context, String title, Object icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        context.pop();
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            AppIcon(icon,
                color: Theme.of(context).colorScheme.primary, size: 20.sp),
            SizedBox(width: 16.w),
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAttendeeAction(String action, Map<String, dynamic> attendee) {
    switch (action) {
      case 'view':
        _showAttendeeDetails(attendee);
        break;
      case 'contact':
        _contactAttendee(attendee);
        break;
      case 'refund':
        _issueRefund(attendee);
        break;
    }
  }

  void _showAttendeeDetails(Map<String, dynamic> attendee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Attendee Details',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface, fontSize: 16.sp),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(context, 'Name', attendee['name']),
            _buildDetailRow(context, 'Email', attendee['email']),
            _buildDetailRow(context, 'Phone', attendee['phone']),
            _buildDetailRow(context, 'Ticket Type', attendee['ticketType']),
            _buildDetailRow(context, 'Purchase Date', attendee['purchaseDate']),
            _buildDetailRow(context, 'Status', attendee['status']),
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

  Widget _buildDetailRow(BuildContext context, String label, String value) {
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

  void _contactAttendee(Map<String, dynamic> attendee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening email to ${attendee['name']}...'),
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

  void _sendBulkEmail() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening bulk email composer...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  void _checkInAll() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Checking in all confirmed attendees...'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  void _showEventStats() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening event statistics...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }
}
