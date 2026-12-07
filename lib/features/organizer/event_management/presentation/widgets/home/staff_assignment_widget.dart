import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/event_assignment/domain/entities/staff_event_assignment_entity.dart';
import 'package:eventhub/features/staff/management/domain/entities/staff_entity.dart';
import 'package:eventhub/features/staff/management/domain/repositories/staff_management_repository.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';

class StaffAssignmentWidget extends StatefulWidget {
  final List<StaffAssignmentData> initialAssignments;
  final Function(List<StaffAssignmentData>) onAssignmentsChanged;
  final String organizerId;

  const StaffAssignmentWidget({
    super.key,
    required this.initialAssignments,
    required this.onAssignmentsChanged,
    required this.organizerId,
  });

  @override
  State<StaffAssignmentWidget> createState() => _StaffAssignmentWidgetState();
}

class _StaffAssignmentWidgetState extends State<StaffAssignmentWidget> {
  List<StaffEntity> _availableStaff = [];
  List<String> _selectedStaffIds = [];
  Map<String, StaffRole> _staffRoles = {};
  bool _isLoadingStaff = false;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _initializeFromExistingAssignments();
    _loadAvailableStaff();
  }

  void _initializeFromExistingAssignments() {
    for (final assignment in widget.initialAssignments) {
      _selectedStaffIds.add(assignment.staffId);
      _staffRoles[assignment.staffId] = assignment.role;
    }
  }

  Future<void> _loadAvailableStaff() async {
    setState(() {
      _isLoadingStaff = true;
    });

    try {
      final staffRepository = getIt<StaffManagementRepository>();
      final staff = await staffRepository.getOrganizerStaff(
        organizerId: widget.organizerId,
      );

      setState(() {
        _availableStaff = staff;
        _isLoadingStaff = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingStaff = false;
      });
    }
  }

  void _toggleStaffSelection(String staffId) {
    setState(() {
      if (_selectedStaffIds.contains(staffId)) {
        _selectedStaffIds.remove(staffId);
        _staffRoles.remove(staffId);
      } else {
        _selectedStaffIds.add(staffId);
        _staffRoles[staffId] = StaffRole.staff; // Default role
      }
    });
    _updateAssignments();
  }

  void _updateStaffRole(String staffId, StaffRole role) {
    setState(() {
      _staffRoles[staffId] = role;
    });
    _updateAssignments();
  }

  void _updateAssignments() {
    final assignments = _selectedStaffIds.map((staffId) {
      final staff = _availableStaff.firstWhere((s) => s.id == staffId);
      final role = _staffRoles[staffId] ?? StaffRole.staff;

      return StaffAssignmentData(
        staffId: staffId,
        staffEmail: staff.email,
        staffName: staff.name,
        role: role,
        permissions: role.defaultPermissions,
      );
    }).toList();

    widget.onAssignmentsChanged(assignments);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Staff Assignments',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${_selectedStaffIds.length} selected',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),

        // Staff Selection Dropdown
        _buildStaffSelectionDropdown(context),
        SizedBox(height: 16.h),

        // Selected Staff List
        if (_selectedStaffIds.isNotEmpty) ...[
          Text(
            'Selected Staff Members',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          ..._selectedStaffIds.map((staffId) {
            final staff = _availableStaff.firstWhere((s) => s.id == staffId);
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _buildSelectedStaffCard(context, staff),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildStaffSelectionDropdown(BuildContext context) {
    if (_isLoadingStaff) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant, width: 1),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.h,
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 2,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Loading staff members...',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      );
    }

    if (_availableStaff.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant, width: 1),
        ),
        child: Column(
          children: [
            AppIcon(
              AppIcons.users,
              size: 32.sp,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 8.h),
            Text(
              'No staff members found',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Staff members need to register with "Staff" role',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant, width: 1),
      ),
      child: Column(
        children: [
          // Dropdown Header
          GestureDetector(
            onTap: () {
              setState(() {
                _isDropdownOpen = !_isDropdownOpen;
              });
            },
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  AppIcon(
                    AppIcons.users,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      _selectedStaffIds.isEmpty
                          ? 'Select Staff Members'
                          : '${_selectedStaffIds.length} staff member${_selectedStaffIds.length == 1 ? '' : 's'} selected',
                      style: TextStyle(
                        color: _selectedStaffIds.isEmpty
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : Theme.of(context).colorScheme.onSurface,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AppIcon(
                    _isDropdownOpen
                        ? AppIcons.caretUp
                        : AppIcons.caretDown,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),

          // Dropdown Content
          if (_isDropdownOpen) ...[
            Divider(
              color: Theme.of(context).colorScheme.outlineVariant,
              height: 1,
              thickness: 1,
            ),
            Container(
              constraints: BoxConstraints(
                maxHeight: 200.h,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _availableStaff.length,
                itemBuilder: (context, index) {
                  final staff = _availableStaff[index];
                  final isSelected = _selectedStaffIds.contains(staff.id);

                  return _buildStaffCheckboxItem(context, staff, isSelected);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStaffCheckboxItem(
      BuildContext context, StaffEntity staff, bool isSelected) {
    return GestureDetector(
      onTap: () => _toggleStaffSelection(staff.id),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 20.w,
              height: 20.h,
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: isSelected
                  ? AppIcon(
                      AppIcons.check,
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 14.sp,
                    )
                  : null,
            ),
            SizedBox(width: 12.w),

            // Staff Avatar
            CircleAvatar(
              radius: 16.r,
              backgroundColor: Theme.of(context).colorScheme.primary,
              backgroundImage: staff.profileImageUrl != null
                  ? NetworkImage(staff.profileImageUrl!)
                  : null,
              child: staff.profileImageUrl == null
                  ? Text(
                      staff.name.isNotEmpty ? staff.name[0].toUpperCase() : 'S',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 12.w),

            // Staff Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.name,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    staff.email,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedStaffCard(BuildContext context, StaffEntity staff) {
    final role = _staffRoles[staff.id] ?? StaffRole.staff;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant, width: 1),
      ),
      child: Row(
        children: [
          // Staff Avatar
          CircleAvatar(
            radius: 20.r,
            backgroundColor: Theme.of(context).colorScheme.primary,
            backgroundImage: staff.profileImageUrl != null
                ? NetworkImage(staff.profileImageUrl!)
                : null,
            child: staff.profileImageUrl == null
                ? Text(
                    staff.name.isNotEmpty ? staff.name[0].toUpperCase() : 'S',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          SizedBox(width: 16.w),

          // Staff Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  staff.email,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),

          // Role Selector
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  width: 1),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<StaffRole>(
                value: role,
                isDense: true,
                dropdownColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                icon: AppIcon(AppIcons.caretDown,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 16.sp),
                items: StaffRole.values.map((r) {
                  return DropdownMenuItem(
                    value: r,
                    child: Text(
                      r.displayName,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 12.sp),
                    ),
                  );
                }).toList(),
                onChanged: (newRole) {
                  if (newRole != null) {
                    _updateStaffRole(staff.id, newRole);
                  }
                },
              ),
            ),
          ),
          SizedBox(width: 8.w),

          // Remove Button
          GestureDetector(
            onTap: () => _toggleStaffSelection(staff.id),
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: AppIcon(
                AppIcons.close,
                color: Theme.of(context).colorScheme.error,
                size: 16.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Data class for staff assignment
class StaffAssignmentData {
  final String staffId;
  final String staffEmail;
  final String staffName;
  final StaffRole role;
  final List<StaffPermission> permissions;

  const StaffAssignmentData({
    required this.staffId,
    required this.staffEmail,
    required this.staffName,
    required this.role,
    required this.permissions,
  });

  StaffAssignmentData copyWith({
    String? staffId,
    String? staffEmail,
    String? staffName,
    StaffRole? role,
    List<StaffPermission>? permissions,
  }) {
    return StaffAssignmentData(
      staffId: staffId ?? this.staffId,
      staffEmail: staffEmail ?? this.staffEmail,
      staffName: staffName ?? this.staffName,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
    );
  }
}
