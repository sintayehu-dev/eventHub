import 'package:cloud_firestore/cloud_firestore.dart';

/// One person attending an event, built from a ticket in Firestore.
class OrganizerAttendee {
  const OrganizerAttendee({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.ticketType,
    required this.purchaseDate,
    required this.isCheckedIn,
    required this.isCancelled,
    required this.isPending,
  });

  /// The ticket document id.
  final String id;
  final String name;
  final String email;
  final String phone;
  final String ticketType;
  final DateTime? purchaseDate;
  final bool isCheckedIn;
  final bool isCancelled;
  final bool isPending;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get purchaseDateLabel {
    final d = purchaseDate;
    if (d == null) return '—';
    return '${_months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

/// Reads the people who bought tickets for an event.
class OrganizerAttendeeLoader {
  OrganizerAttendeeLoader({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Every ticket holder of [eventId], newest purchase first.
  Future<List<OrganizerAttendee>> load(String eventId) async {
    final snapshot = await _firestore
        .collection('tickets')
        .where('eventId', isEqualTo: eventId)
        .get();

    // Look up each buyer's profile once, for names/emails missing on tickets.
    final userIds = <String>{};
    for (final doc in snapshot.docs) {
      final userId = _userIdOf(doc.data());
      if (userId != null) userIds.add(userId);
    }
    final profiles = <String, Map<String, dynamic>>{};
    await Future.wait(userIds.map((uid) async {
      try {
        final user = await _firestore.collection('users').doc(uid).get();
        final data = user.data();
        if (data != null) profiles[uid] = data;
      } catch (_) {
        // A missing or unreadable profile just means we fall back to ticket data.
      }
    }));

    final attendees = snapshot.docs.map((doc) {
      final data = doc.data();
      final userId = _userIdOf(data);
      return _fromTicket(
          doc.id, data, userId == null ? null : profiles[userId]);
    }).toList();

    attendees.sort((a, b) {
      final ad = a.purchaseDate;
      final bd = b.purchaseDate;
      if (ad == null && bd == null) return a.name.compareTo(b.name);
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });
    return attendees;
  }

  /// Marks a ticket as checked in (or undoes it). Uses the same fields the
  /// staff scanner reads, so both sides always agree.
  Future<void> setCheckedIn(String ticketId, bool checkedIn) {
    return _firestore.collection('tickets').doc(ticketId).update({
      'attendeeStatus': checkedIn ? 'checkedIn' : 'registered',
      'checkInTime': checkedIn ? FieldValue.serverTimestamp() : null,
    });
  }

  String? _userIdOf(Map<String, dynamic> data) {
    final value = data['userId'] ??
        data['purchasedBy'] ??
        data['ownerId'] ??
        data['buyerId'];
    final text = value?.toString() ?? '';
    return text.isEmpty ? null : text;
  }

  DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static const _genericNames = {'Demo User', 'Test User', 'Unknown'};

  OrganizerAttendee _fromTicket(
    String id,
    Map<String, dynamic> data,
    Map<String, dynamic>? profile,
  ) {
    String? firstText(List<dynamic> candidates) {
      for (final c in candidates) {
        final text = c?.toString().trim() ?? '';
        if (text.isNotEmpty && !_genericNames.contains(text)) return text;
      }
      return null;
    }

    final email =
        firstText([data['ticketHolderEmail'], profile?['email']]) ?? '';

    String? profileName() {
      if (profile == null) return null;
      final direct = firstText([profile['displayName'], profile['name']]);
      if (direct != null) return direct;
      final first = profile['firstName']?.toString().trim() ?? '';
      final last = profile['lastName']?.toString().trim() ?? '';
      final full = '$first $last'.trim();
      return full.isEmpty ? null : full;
    }

    String nameFromEmail() {
      if (!email.contains('@')) return 'Guest Attendee';
      final prefix = email.split('@').first;
      final words = prefix
          .split(RegExp(r'[._-]'))
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}');
      final name = words.join(' ');
      return name.isEmpty ? 'Guest Attendee' : name;
    }

    final name = firstText([data['ticketHolderName'], data['attendeeName']]) ??
        profileName() ??
        nameFromEmail();

    final ticketStatus = (data['status'] as String? ?? '').toLowerCase();
    final attendeeStatus =
        (data['attendeeStatus'] as String? ?? '').toLowerCase();
    final checkedIn = attendeeStatus == 'checkedin' ||
        attendeeStatus == 'checked_in' ||
        ticketStatus == 'used' ||
        data['checkInTime'] != null ||
        data['checkInDate'] != null;

    return OrganizerAttendee(
      id: id,
      name: name,
      email: email,
      phone: firstText([data['ticketHolderPhone'], profile?['phone']]) ?? '—',
      ticketType: (data['ticketTypeName'] as String?)?.trim().isNotEmpty == true
          ? (data['ticketTypeName'] as String).trim()
          : 'General',
      purchaseDate: _date(data['purchaseDate']) ?? _date(data['createdAt']),
      isCheckedIn: checkedIn,
      isCancelled: ticketStatus == 'cancelled' ||
          ticketStatus == 'refunded' ||
          attendeeStatus == 'cancelled',
      isPending: ticketStatus == 'pending',
    );
  }
}
