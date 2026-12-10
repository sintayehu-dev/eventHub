import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Phosphor icon weights bundled under `assets/icons/phosphor/`.
enum AppIconWeight { regular, bold, fill }

/// Names of Phosphor icons used in the app. Pass them to [AppIcon].
abstract final class AppIcons {
  static const home = 'house';
  static const search = 'magnifying-glass';
  static const ticket = 'ticket';
  static const user = 'user';
  static const music = 'music-notes';
  static const tech = 'laptop';
  static const art = 'palette';
  static const sports = 'soccer-ball';
  static const grid = 'squares-four';
  static const pin = 'map-pin';
  static const celebration = 'confetti';
  static const close = 'x';
  static const filter = 'sliders-horizontal';
  static const calendar = 'calendar-blank';
  static const calendarEmpty = 'calendar-x';
  static const edit = 'pencil-simple';
  static const sun = 'sun';
  static const moon = 'moon';
  static const error = 'warning-circle';
  static const logout = 'sign-out';
  static const warning = 'warning';
  static const payment = 'credit-card';
  static const wallet = 'wallet';
  static const phone = 'device-mobile';
  static const check = 'check';
  static const arrowRight = 'arrow-right';
  static const lock = 'lock-simple';
  static const minus = 'minus';
  static const plus = 'plus';
  static const refresh = 'arrow-clockwise';
  static const clock = 'clock';
  static const qr = 'qr-code';
  static const share = 'share-network';
  static const info = 'info';
  static const checkCircle = 'check-circle';
  static const pending = 'hourglass';
  static const cancel = 'x-circle';
  static const chevronRight = 'caret-right';
  static const shield = 'shield-check';
  static const bell = 'bell';
  static const help = 'question';
  static const document = 'file-text';
  static const event = 'calendar-dots';
  static const chartLineUp = 'chart-line-up';
  static const users = 'users';
  static const chartBar = 'chart-bar';
  static const caretLeft = 'caret-left';
  static const camera = 'camera';
  static const images = 'images';
  static const trash = 'trash';
  static const calendarCheck = 'calendar-check';
  static const envelopeSimple = 'envelope-simple';
  static const globe = 'globe';
  static const compass = 'compass';
  static const eyeSlash = 'eye-slash';
  static const eye = 'eye';
  static const money = 'money';
  static const tag = 'tag';
  static const trendUp = 'trend-up';
  static const trendDown = 'trend-down';
  static const arrowLeft = 'arrow-left';
  static const downloadSimple = 'download-simple';
  static const dotsThreeVertical = 'dots-three-vertical';
  static const prohibit = 'prohibit';
  static const table = 'table';
  static const filePdf = 'file-pdf';
  static const copy = 'copy';
  static const gear = 'gear';
  static const image = 'image';
  static const notePencil = 'note-pencil';
  static const usersThree = 'users-three';
  static const plusCircle = 'plus-circle';
  static const scan = 'scan';
  static const calendarPlus = 'calendar-plus';
  static const lightning = 'lightning';
  static const megaphone = 'megaphone';
  static const dotsThree = 'dots-three';
  static const caretUp = 'caret-up';
  static const caretDown = 'caret-down';
  static const heart = 'heart';
  static const identificationBadge = 'identification-badge';
  static const briefcase = 'briefcase';
  static const clipboardText = 'clipboard-text';
  static const timer = 'timer';
  static const headset = 'headset';
  static const phoneCall = 'phone';
  static const chatCircle = 'chat-circle';
}

/// Renders either a Phosphor icon (by name, see [AppIcons]) or a Material
/// [IconData], so shared widgets can accept both.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.weight = AppIconWeight.regular,
  });

  /// A Phosphor icon name (`String`) or a Material [IconData].
  final Object icon;
  final double? size;
  final Color? color;
  final AppIconWeight weight;

  /// Phosphor glyphs fill their whole box (Material's have padding), so they
  /// are drawn slightly smaller to look the same size at a given `size`.
  static const double glyphScale = 0.85;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? 20;
    final resolvedColor = color ?? iconTheme.color;
    final value = icon;
    if (value is IconData) {
      return Icon(value, size: resolvedSize, color: resolvedColor);
    }
    final name = value as String;
    final suffix = weight == AppIconWeight.regular ? '' : '-${weight.name}';
    return SizedBox(
      width: resolvedSize,
      height: resolvedSize,
      child: Center(
        child: SvgPicture.asset(
          'assets/icons/phosphor/${weight.name}/$name$suffix.svg',
          width: resolvedSize * glyphScale,
          height: resolvedSize * glyphScale,
          colorFilter: resolvedColor == null
              ? null
              : ColorFilter.mode(resolvedColor, BlendMode.srcIn),
        ),
      ),
    );
  }
}
