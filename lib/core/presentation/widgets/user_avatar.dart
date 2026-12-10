import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Circle avatar of the signed-in user. Shows the account photo (kept live from
/// the user's Firestore profile, the same source the profile page uses) and
/// falls back to the first letter of [name].
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.size = 48});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    String? uid;
    String? cachedPhoto;
    try {
      final user = getIt<UserService>().getCurrentUser();
      uid = user?.uid;
      cachedPhoto = user?.photoUrl;
    } catch (_) {
      // Not signed in yet; the initial fallback is shown.
    }

    if (uid == null) return _build(context, cachedPhoto);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        final photo = snapshot.data?.data()?['photoURL'] as String?;
        return _build(context, (photo?.isNotEmpty ?? false) ? photo : cachedPhoto);
      },
    );
  }

  Widget _build(BuildContext context, String? photoUrl) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmed = name.trim();
    final initial = Text(
      trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase(),
      style: theme.textTheme.titleMedium?.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        shape: BoxShape.circle,
      ),
      child: (photoUrl != null && photoUrl.isNotEmpty)
          ? Image.network(
              photoUrl,
              width: size.w,
              height: size.w,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => initial,
            )
          : initial,
    );
  }
}
