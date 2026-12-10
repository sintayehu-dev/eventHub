import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/presentation/widgets/confirm_sheet.dart';
import 'package:eventhub/core/utils/app_helpers.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/features/organizer/event_management/application/event_management/bloc/event_management_bloc.dart';
import 'package:eventhub/features/organizer/event_management/domain/entities/event_category_description.dart';
import 'package:eventhub/features/organizer/event_management/domain/entities/event_entity.dart';
import 'package:eventhub/features/organizer/event_management/infrastructure/services/osm_geocoding_service.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/location_picker_screen.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/staff_creation_widget.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/event_basic_info_section.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/event_banner_section.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/event_location_date_time_section.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/ticket_types_section.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/event_capacity_section.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/create_event_header.dart';
import 'package:eventhub/features/organizer/event_management/presentation/widgets/create/ticket_type_data.dart';

class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EventManagementBloc>(),
      child: const CreateEventView(),
    );
  }
}

class CreateEventView extends StatefulWidget {
  const CreateEventView({super.key});

  @override
  State<CreateEventView> createState() => _CreateEventViewState();
}

class _CreateEventViewState extends State<CreateEventView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _capacityController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  EventCategory? _selectedCategory;
  String? _selectedImagePath;
  LatLng? _pickedPoint;

  /// The description we filled in from the category, so we only ever replace
  /// our own text and never something the organizer wrote.
  String? _autoDescription;

  // Ticket Types Management
  final List<TicketTypeData> _ticketTypes = [];

  // Staff Creation Management
  final List<StaffCreationData> _staffMembers = [];

  // Validation state
  bool _showValidationErrors = false;
  String? _categoryError;
  String? _dateTimeError;
  final Map<int, String> _ticketTypeErrors = {};

  // One key per section so we can scroll to whichever one has an error.
  final _basicKey = GlobalKey();
  final _locationKey = GlobalKey();
  final _ticketsKey = GlobalKey();
  final _staffKey = GlobalKey();
  final _capacityKey = GlobalKey();

  /// True once the organizer has typed or picked anything worth keeping.
  bool get _isDirty =>
      _titleController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty ||
      _locationController.text.trim().isNotEmpty ||
      _capacityController.text.trim().isNotEmpty ||
      _selectedCategory != null ||
      _selectedDate != null ||
      _selectedTime != null ||
      _selectedImagePath != null ||
      _pickedPoint != null ||
      _staffMembers.isNotEmpty;

  Future<void> _onBackPressed() async {
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showConfirmSheet(
      context,
      title: 'Discard this event?',
      message: "You haven't created it yet. Your changes will be lost.",
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      icon: AppIcons.warning,
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    // Add a default ticket type
    _addDefaultTicketType();
  }

  void _addDefaultTicketType() {
    _ticketTypes.add(TicketTypeData(
      name: 'General Admission',
      description: 'Standard event ticket',
      price: 0.0,
      quantity: 100,
      isActive: true,
    ));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    for (final ticketType in _ticketTypes) {
      ticketType.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return BlocListener<EventManagementBloc, EventManagementState>(
      listenWhen: (previous, current) {
        // Listen for error states
        if (current.hasError && current.errorMessage.isNotEmpty) {
          return true;
        }
        // Listen for successful event creation
        if (previous.isCreating &&
            !current.isCreating &&
            !current.hasError &&
            current.selectedEvent != null) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        if (state.hasError && state.errorMessage.isNotEmpty) {
          AppHelpers.showErrorSnackBar(context, state.errorMessage);
        } else if (!state.isCreating &&
            state.selectedEvent != null &&
            !state.hasError) {
          // Event created successfully, navigate back and show success message
          AppHelpers.showSuccessSnackBar(
              context, 'Event created successfully!');
          Navigator.of(context).pop();
        }
      },
      child: PopScope(
        // Back always goes through _onBackPressed so unsaved work isn't lost.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onBackPressed();
        },
        child: Scaffold(
          appBar: const PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: CreateEventHeader(),
          ),
          body: BlocBuilder<EventManagementBloc, EventManagementState>(
            builder: (context, state) {
              final isLoading = state.isCreating;
              final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

              // The button shows the loader; block edits while creating.
              return AbsorbPointer(
                absorbing: isLoading,
                child: Column(
                  children: [
                    Expanded(child: _buildForm(context)),
                    // Give the fields the space while the keyboard is open.
                    if (!keyboardOpen) _buildBottomBar(context, isLoading),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KeyedSubtree(
              key: _basicKey,
              child: EventBasicInfoSection(
                titleController: _titleController,
                descriptionController: _descriptionController,
                selectedCategory: _selectedCategory?.displayName,
                categories:
                    EventCategory.values.map((e) => e.displayName).toList(),
                onCategoryChanged: (newValue) {
                  setState(() {
                    _selectedCategory = EventCategory.values.firstWhere(
                      (e) => e.displayName == newValue,
                    );
                    _categoryError =
                        null; // Clear error when category is selected
                    _applySuggestedDescription(_selectedCategory!);
                  });
                },
                categoryError: _showValidationErrors ? _categoryError : null,
              ),
            ),
            SizedBox(height: 16.h),
            EventBannerSection(
              selectedImagePath: _selectedImagePath,
              onImageSelected: (imagePath) {
                setState(() {
                  _selectedImagePath = imagePath;
                });
              },
            ),
            SizedBox(height: 16.h),
            KeyedSubtree(
              key: _locationKey,
              child: EventLocationDateTimeSection(
                locationController: _locationController,
                selectedDate: _selectedDate,
                selectedTime: _selectedTime,
                onSelectDate: () => _selectDate(context),
                onSelectTime: () => _selectTime(context),
                onPickOnMap: _pickOnMap,
                pickedPoint: _pickedPoint,
                dateTimeError: _showValidationErrors ? _dateTimeError : null,
              ),
            ),
            SizedBox(height: 16.h),
            KeyedSubtree(
              key: _ticketsKey,
              child: TicketTypesSection(
                ticketTypes: _ticketTypes,
                onAddTicketType: _addTicketType,
                onRemoveTicketType: _removeTicketType,
                errors: _ticketTypeErrors,
              ),
            ),
            SizedBox(height: 16.h),
            KeyedSubtree(
              key: _staffKey,
              child: _StaffCard(
                child: StaffCreationWidget(
                  initialStaffMembers: _staffMembers,
                  onStaffMembersChanged: (staffMembers) {
                    setState(() {
                      _staffMembers.clear();
                      _staffMembers.addAll(staffMembers);
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 16.h),
            KeyedSubtree(
              key: _capacityKey,
              child: EventCapacitySection(
                capacityController: _capacityController,
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, bool isLoading) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        14.h,
        20.w,
        MediaQuery.of(context).padding.bottom + 14.h,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: AppButton(
        label: 'Create event',
        icon: AppIcons.arrowRight,
        variant: AppButtonVariant.accent,
        isLoading: isLoading,
        onPressed: () => _createEvent(context),
      ),
    );
  }

  /// Fills the description with a short line for [category], unless the
  /// organizer has already written their own.
  void _applySuggestedDescription(EventCategory category) {
    final current = _descriptionController.text.trim();
    final untouched = current.isEmpty || current == _autoDescription;
    if (!untouched) return;
    final suggestion = category.suggestedDescription;
    _descriptionController.text = suggestion;
    _autoDescription = suggestion;
  }

  /// Runs [action] (a picker, sheet or page) with no text field focused.
  ///
  /// Flutter gives focus back to the last field when a route closes, which
  /// would reopen the keyboard and scroll the page up to that field. So focus
  /// is cleared before opening and again once we are back.
  Future<T?> _withoutFocus<T>(Future<T?> Function() action) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await action();
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusManager.instance.primaryFocus?.unfocus();
      });
    }
    return result;
  }

  Future<void> _pickOnMap() async {
    final picked = await _withoutFocus(
      () => Navigator.of(context).push<PickedLocation>(
        MaterialPageRoute(
          builder: (_) => LocationPickerScreen(initial: _pickedPoint),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pickedPoint = picked.latLng;
      _locationController.text = picked.address;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await _withoutFocus(
      () => showDatePicker(
        context: context,
        initialDate:
            _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateTimeError = null; // Clear error when date is selected
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await _withoutFocus(
      () => showTimePicker(
        context: context,
        // Most events start in the evening, so begin there.
        initialTime: _selectedTime ?? const TimeOfDay(hour: 18, minute: 0),
      ),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        _dateTimeError = null; // Clear error when time is selected
      });
    }
  }

  void _addTicketType() {
    setState(() {
      _ticketTypes.add(TicketTypeData(
        name: 'Ticket Type ${_ticketTypes.length + 1}',
        description: '',
        price: 0.0,
        quantity: 50,
        isActive: true,
      ));
    });
  }

  void _removeTicketType(int index) {
    if (_ticketTypes.length > 1) {
      setState(() {
        _ticketTypes[index].dispose();
        _ticketTypes.removeAt(index);
      });
    }
  }

  void _createEvent(BuildContext context) async {
    // Clear previous validation errors
    setState(() {
      _showValidationErrors = true;
      _categoryError = null;
      _dateTimeError = null;
      _ticketTypeErrors.clear();
    });

    // Validate form fields
    if (!_formKey.currentState!.validate()) {
      // The text validators live in the first two sections.
      final basicMissing = _titleController.text.trim().isEmpty ||
          _descriptionController.text.trim().isEmpty;
      _scrollTo(basicMissing ? _basicKey : _locationKey);
      return;
    }

    // Validate category
    if (_selectedCategory == null) {
      setState(() {
        _categoryError = 'Please select an event category';
      });
      AppHelpers.showErrorSnackBar(context, 'Please select an event category');
      _scrollTo(_basicKey);
      return;
    }

    // Validate date and time
    if (_selectedDate == null || _selectedTime == null) {
      setState(() {
        _dateTimeError = 'Please select event date and time';
      });
      AppHelpers.showErrorSnackBar(
          context, 'Please select event date and time');
      _scrollTo(_locationKey);
      return;
    }

    // The event must start in the future.
    final startsAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    if (!startsAt.isAfter(DateTime.now())) {
      setState(() {
        _dateTimeError = 'Pick a start time in the future';
      });
      AppHelpers.showErrorSnackBar(context, 'Pick a start time in the future');
      _scrollTo(_locationKey);
      return;
    }

    // Validate ticket types
    // Keep the first problem found for each ticket and show it on that card.
    final ticketErrors = <int, String>{};
    for (int i = 0; i < _ticketTypes.length; i++) {
      final ticketType = _ticketTypes[i];
      final price = double.tryParse(ticketType.priceController.text.trim());
      final quantity = int.tryParse(ticketType.quantityController.text.trim());
      if (ticketType.nameController.text.trim().isEmpty) {
        ticketErrors[i] = 'Ticket name is required';
      } else if (price == null || price < 0) {
        ticketErrors[i] = 'Enter a valid price (0 for free)';
      } else if (quantity == null || quantity <= 0) {
        ticketErrors[i] = 'Quantity must be at least 1';
      }
    }

    if (ticketErrors.isNotEmpty) {
      setState(() => _ticketTypeErrors.addAll(ticketErrors));
      AppHelpers.showErrorSnackBar(context, 'Please fix the highlighted ticket');
      _scrollTo(_ticketsKey);
      return;
    }

    // Validate staff members
    for (int i = 0; i < _staffMembers.length; i++) {
      final staffMember = _staffMembers[i];
      String? problem;
      if (staffMember.name.trim().isEmpty) {
        problem = 'name is required';
      } else if (staffMember.email.trim().isEmpty) {
        problem = 'email is required';
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
          .hasMatch(staffMember.email.trim())) {
        problem = 'enter a valid email';
      }
      if (problem != null) {
        AppHelpers.showErrorSnackBar(
            context, 'Staff member ${i + 1}: $problem');
        _scrollTo(_staffKey);
        return;
      }
    }

    // Validate capacity
    final capacity = int.tryParse(_capacityController.text.trim());
    if (capacity == null || capacity <= 0) {
      AppHelpers.showErrorSnackBar(
          context, 'Please enter a valid event capacity');
      _scrollTo(_capacityKey);
      return;
    }

    // Capacity must cover every ticket on sale.
    final totalTickets = _ticketTypes.fold<int>(
      0,
      (sum, t) => sum + (int.tryParse(t.quantityController.text.trim()) ?? 0),
    );
    if (totalTickets > capacity) {
      AppHelpers.showErrorSnackBar(
        context,
        'Capacity ($capacity) is lower than the $totalTickets tickets on sale',
      );
      _scrollTo(_capacityKey);
      return;
    }

    final userService = getIt<UserService>();
    final currentUser = userService.getCurrentUser()!;

    final eventDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final ticketTypeRequests = _ticketTypes.map((ticketType) {
      return CreateTicketTypeRequest(
        name: ticketType.nameController.text.trim(),
        description: ticketType.descriptionController.text.trim(),
        price: double.tryParse(ticketType.priceController.text) ?? 0.0,
        quantity: int.tryParse(ticketType.quantityController.text) ?? 0,
      );
    }).toList();

    final staffMemberRequests = _staffMembers.map((staffMember) {
      return CreateStaffMemberRequest(
        name: staffMember.name.trim(),
        email: staffMember.email.trim(),
        password: staffMember.password,
        role: staffMember.role.name,
        permissions: staffMember.permissions.map((p) => p.name).toList(),
      );
    }).toList();

    final request = CreateEventRequest(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      bannerImagePath: _selectedImagePath,
      location: _locationController.text.trim(),
      dateTime: eventDateTime,
      category: _selectedCategory!,
      ticketTypes: ticketTypeRequests,
      maxCapacity: capacity,
      staffMembers: staffMemberRequests,
      // Venue coordinates, so attendees can later see the venue on a map.
      metadata: _pickedPoint == null
          ? null
          : {
              'latitude': _pickedPoint!.latitude,
              'longitude': _pickedPoint!.longitude,
            },
    );

    // Create the event
    context.read<EventManagementBloc>().add(
          EventManagementEvent.createEvent(
            organizerId: currentUser.uid,
            request: request,
          ),
        );
  }

  /// Scrolls the section with [key] into view, after the error state rebuilds.
  void _scrollTo(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.05,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    });
  }
}

/// White card that gives the staff block the same look as the other sections.
class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
