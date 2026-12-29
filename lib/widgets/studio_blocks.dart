import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Studio Dizayneri tərəfindən yaradılan komponentlər və qat düzülüşü.
/// Bu fayl həm əl ilə kod yazıldıqda, həm də Sürükle-Burax dizaynerində iki-tərəfli yenilənir.
class StudioLayoutConfig {
  StudioLayoutConfig._();

  static const double cardRadius = 18;
  static const double ticketFontSize = 36;

  // @studio-layout-start
  static const Map<String, List<String>> screenOrders = {
    'auth': ['core:auth_header', 'core:auth_card', 'core:auth_footer'],
    'company': ['core:company_code', 'core:company_list'],
    'branch': ['core:branch_header', 'core:branch_list', 'core:branch_next'],
    'queue': ['core:ticket_card', 'core:services_list'],
    'reserve': ['core:reserve_form', 'core:reserve_list'],
    'notifications': ['core:notifications_header', 'core:notifications_list'],
    'profile': ['core:profile_card'],
  };

  static const Set<String> hiddenLayers = {};
  // @studio-layout-end

  static bool isVisible(String layerId) => !hiddenLayers.contains(layerId);

  static List<String> orderFor(String screen, List<String> fallback) {
    return screenOrders[screen] ?? fallback;
  }
}

class StudioIconHelper {
  static IconData resolve(String name) {
    switch (name) {
      case 'confirmation_number':
        return Icons.confirmation_number_outlined;
      case 'calendar':
        return Icons.calendar_month_outlined;
      case 'notifications':
        return Icons.notifications_outlined;
      case 'person':
        return Icons.person_outline;
      case 'star':
        return Icons.star_outline_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'info':
        return Icons.info_outline_rounded;
      case 'check':
        return Icons.check_circle_outline_rounded;
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'arrow_forward':
        return Icons.arrow_forward_rounded;
      case 'support':
        return Icons.support_agent_outlined;
      case 'qr':
        return Icons.qr_code_2_rounded;
      case 'add':
        return Icons.add_rounded;
      case 'schedule':
        return Icons.schedule_rounded;
      case 'layers':
        return Icons.layers_outlined;
      case 'settings':
        return Icons.settings_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'phone':
        return Icons.phone_outlined;
      case 'email':
        return Icons.email_outlined;
      case 'credit_card':
        return Icons.credit_card_outlined;
      default:
        return Icons.widgets_outlined;
    }
  }
}

class StudioBlocksRenderer {
  static List<Widget> buildForScreen(
    BuildContext context,
    String screen, {
    String slot = 'all',
    void Function(String targetScreen)? onNavigate,
  }) {
    final all = _buildRawForScreen(context, screen, onNavigate);
    if (slot == 'all') return all.map((e) => e.widget).toList();
    return all.where((e) => e.slot == slot).map((e) => e.widget).toList();
  }

  static Widget? buildById(
    BuildContext context,
    String screen,
    String widgetId, {
    void Function(String targetScreen)? onNavigate,
  }) {
    final all = _buildRawForScreen(context, screen, onNavigate);
    for (final item in all) {
      if (item.id == widgetId) return item.widget;
    }
    return null;
  }

  static List<_SlottedWidget> _buildRawForScreen(
    BuildContext context,
    String screen,
    void Function(String targetScreen)? onNavigate,
  ) {
    switch (screen) {
      // @studio-screen:auth-start
      case 'auth':
        return [];
      // @studio-screen:auth-end
      // @studio-screen:company-start
      case 'company':
        return [];
      // @studio-screen:company-end
      // @studio-screen:branch-start
      case 'branch':
        return [];
      // @studio-screen:branch-end
      // @studio-screen:queue-start
      case 'queue':
        return [];
      // @studio-screen:queue-end
      // @studio-screen:reserve-start
      case 'reserve':
        return [];
      // @studio-screen:reserve-end
      // @studio-screen:notifications-start
      case 'notifications':
        return [];
      // @studio-screen:notifications-end
      // @studio-screen:profile-start
      case 'profile':
        return [];
      // @studio-screen:profile-end
      default:
        return [];
    }
  }
}

class _SlottedWidget {
  final String id;
  final String slot;
  final Widget widget;
  const _SlottedWidget(this.id, this.slot, this.widget);
}

// @studio-builders-start
void _studioTriggerAction(
  BuildContext context,
  String targetScreen,
  String fallbackText,
  void Function(String)? onNavigate,
) {
  if (targetScreen.isNotEmpty && onNavigate != null) {
    onNavigate(targetScreen);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(fallbackText), duration: const Duration(seconds: 1)),
    );
  }
}

Widget studioText({
  required String id,
  required String text,
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.w600,
  Color color = AppColors.textPrimary,
  TextAlign textAlign = TextAlign.left,
  double padding = 4,
}) {
  return Padding(
    key: ValueKey(id),
    padding: EdgeInsets.symmetric(vertical: padding),
    child: Text(
      text,
      textAlign: textAlign,
      style: TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color),
    ),
  );
}

Widget studioHeader({
  required String id,
  required String title,
  String subtitle = '',
  String iconName = 'star',
  Color accentColor = AppColors.primary,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accentColor.withAlpha(36),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(StudioIconHelper.resolve(iconName), color: accentColor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget studioButton(
  BuildContext context, {
  required String id,
  required String label,
  String variant = 'filled',
  Color bgColor = AppColors.primary,
  Color textColor = Colors.white,
  double borderRadius = 12,
  bool fullWidth = true,
  String iconName = 'arrow_forward',
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  void handlePress() => _studioTriggerAction(context, targetScreen, label, onNavigate);

  final child = variant == 'outlined'
      ? OutlinedButton.icon(
          onPressed: handlePress,
          icon: Icon(StudioIconHelper.resolve(iconName), size: 17),
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          style: OutlinedButton.styleFrom(
            foregroundColor: bgColor,
            side: BorderSide(color: bgColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        )
      : ElevatedButton.icon(
          onPressed: handlePress,
          icon: Icon(StudioIconHelper.resolve(iconName), size: 17),
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: variant == 'tonal' ? bgColor.withAlpha(36) : bgColor,
            foregroundColor: variant == 'tonal' ? bgColor : textColor,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        );

  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: fullWidth ? SizedBox(width: double.infinity, child: child) : Align(alignment: Alignment.centerLeft, child: child),
  );
}

Widget studioCard({
  required String id,
  required String title,
  String subtitle = '',
  String badge = '',
  Color bgColor = AppColors.surface,
  Color accentColor = AppColors.primary,
  double borderRadius = 16,
  double padding = 14,
  String iconName = 'layers',
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: accentColor.withAlpha(31),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(StudioIconHelper.resolve(iconName), color: accentColor, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
        if (badge.isNotEmpty)
          Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accentColor)),
      ],
    ),
  );
}

Widget studioBanner({
  required String id,
  required String text,
  Color bgColor = AppColors.primarySoft,
  Color textColor = AppColors.primary,
  double borderRadius = 12,
  String iconName = 'info',
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: textColor.withAlpha(72)),
    ),
    child: Row(
      children: [
        Icon(StudioIconHelper.resolve(iconName), color: textColor, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
        ),
      ],
    ),
  );
}

Widget studioMetric({
  required String id,
  required String label,
  required String value,
  String unit = '',
  Color bgColor = AppColors.surface,
  Color textColor = AppColors.primary,
  double borderRadius = 14,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor, fontFamily: 'monospace')),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(unit, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ],
        ),
      ],
    ),
  );
}

Widget studioInput({
  required String id,
  required String label,
  String hintText = '',
  String iconName = 'info',
  bool obscureText = false,
  double borderRadius = 12,
  Color fillColor = AppColors.surface,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        filled: true,
        fillColor: fillColor,
        prefixIcon: Icon(StudioIconHelper.resolve(iconName), size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(borderRadius)),
      ),
    ),
  );
}

Widget studioSwitch({
  required String id,
  required String title,
  String subtitle = '',
  bool defaultValue = true,
  Color activeColor = AppColors.primary,
}) {
  return _StudioSwitchTile(
    key: ValueKey(id),
    title: title,
    subtitle: subtitle,
    defaultValue: defaultValue,
    activeColor: activeColor,
  );
}

class _StudioSwitchTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool defaultValue;
  final Color activeColor;

  const _StudioSwitchTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.defaultValue,
    required this.activeColor,
  });

  @override
  State<_StudioSwitchTile> createState() => _StudioSwitchTileState();
}

class _StudioSwitchTileState extends State<_StudioSwitchTile> {
  late bool _val = widget.defaultValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        value: _val,
        activeColor: widget.activeColor,
        onChanged: (v) => setState(() => _val = v),
        title: Text(widget.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: widget.subtitle.isNotEmpty
            ? Text(widget.subtitle, style: const TextStyle(fontSize: 11.5))
            : null,
      ),
    );
  }
}

Widget studioSpacer({required String id, double height = 12}) => SizedBox(key: ValueKey(id), height: height);

Widget studioDivider({required String id, double thickness = 1, Color color = AppColors.border}) =>
    Divider(key: ValueKey(id), thickness: thickness, color: color, height: 18);

Widget studioBadge({
  required String id,
  required String text,
  String iconName = 'check',
  String variant = 'soft',
  Color bgColor = AppColors.success,
  Color textColor = AppColors.success,
  double borderRadius = 10,
  String align = 'left',
}) {
  final fill = variant == 'filled'
      ? bgColor
      : variant == 'outlined'
          ? Colors.transparent
          : bgColor.withAlpha(32);
  final fg = variant == 'filled' ? Colors.white : textColor;
  final alignment = align == 'center'
      ? Alignment.center
      : align == 'right'
          ? Alignment.centerRight
          : Alignment.centerLeft;

  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(
      alignment: alignment,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: variant == 'outlined' ? bgColor : bgColor.withAlpha(70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(StudioIconHelper.resolve(iconName), size: 14, color: fg),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg)),
          ],
        ),
      ),
    ),
  );
}

Widget studioProgress({
  required String id,
  required String label,
  double value = 65,
  bool showPercent = true,
  Color fillColor = AppColors.primary,
  Color trackColor = AppColors.border,
  double height = 8,
  double borderRadius = 14,
}) {
  final clamped = value.clamp(0, 100);
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            if (showPercent)
              Text('${clamped.round()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fillColor)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: clamped / 100.0,
            minHeight: height,
            color: fillColor,
            backgroundColor: trackColor,
          ),
        ),
      ],
    ),
  );
}

Widget studioAvatarRow({
  required String id,
  required String name,
  String role = '',
  String statusText = '',
  String initials = 'OP',
  Color avatarBg = AppColors.primary,
  Color avatarTextColor = Colors.white,
  Color bgColor = AppColors.surface,
  double borderRadius = 16,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: avatarBg,
          child: Text(initials, style: TextStyle(color: avatarTextColor, fontWeight: FontWeight.w800, fontSize: 13)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              if (role.isNotEmpty)
                Text(role, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
        if (statusText.isNotEmpty)
          Text(statusText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success)),
      ],
    ),
  );
}

Widget studioListTile(
  BuildContext context, {
  required String id,
  required String title,
  String subtitle = '',
  String trailingText = '',
  String iconName = 'schedule',
  Color iconColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: iconColor.withAlpha(30), borderRadius: BorderRadius.circular(9)),
        child: Icon(StudioIconHelper.resolve(iconName), color: iconColor, size: 18),
      ),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText.isNotEmpty)
            Text(trailingText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: iconColor)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
        ],
      ),
      onTap: () => _studioTriggerAction(context, targetScreen, title, onNavigate),
    ),
  );
}

Widget studioHeroCard(
  BuildContext context, {
  required String id,
  required String title,
  String subtitle = '',
  String badge = '',
  String buttonLabel = '',
  Color gradientStart = AppColors.primary,
  Color gradientEnd = const Color(0xFF1E3A8A),
  Color textColor = Colors.white,
  double borderRadius = 18,
  String iconName = 'bolt',
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [gradientStart, gradientEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(borderRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (badge.isNotEmpty)
              Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: textColor.withAlpha(220))),
            Icon(StudioIconHelper.resolve(iconName), color: textColor, size: 20),
          ],
        ),
        const SizedBox(height: 6),
        Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 11.5, color: textColor.withAlpha(215))),
        ],
        if (buttonLabel.isNotEmpty) ...[
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _studioTriggerAction(context, targetScreen, buttonLabel, onNavigate),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: gradientStart,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
        ],
      ],
    ),
  );
}

Widget studioStepper({
  required String id,
  String step1 = 'Filial',
  String step2 = 'Xidmət',
  String step3 = 'Çağırış',
  int activeStep = 2,
  Color activeColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
}) {
  final steps = [step1, step2, step3];
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: List.generate(steps.length, (i) {
        final num = i + 1;
        final done = num <= activeStep;
        return Expanded(
          child: Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: done ? activeColor : AppColors.border,
                child: Text('$num', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: done ? Colors.white : AppColors.textSecondary)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  steps[i],
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: done ? FontWeight.w700 : FontWeight.w500, color: done ? AppColors.textPrimary : AppColors.textSecondary),
                ),
              ),
            ],
          ),
        );
      }),
    ),
  );
}

Widget studioCountdown({
  required String id,
  required String title,
  required String value,
  String subtitle = '',
  String iconName = 'schedule',
  Color accentColor = AppColors.primary,
  Color bgColor = AppColors.primarySoft,
  double borderRadius = 16,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: accentColor.withAlpha(65)),
    ),
    child: Row(
      children: [
        Icon(StudioIconHelper.resolve(iconName), color: accentColor, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accentColor)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: accentColor, fontFamily: 'monospace')),
      ],
    ),
  );
}

Widget studioAccordion({
  required String id,
  required String title,
  required String content,
  bool expandedByDefault = false,
  Color accentColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: ExpansionTile(
      initiallyExpanded: expandedByDefault,
      iconColor: accentColor,
      shape: const Border(),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(content, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
        ),
      ],
    ),
  );
}

Widget studioChips({
  required String id,
  String title = '',
  String options = 'Hamısı, Sürətli, VIP',
  int selectedIndex = 0,
  Color activeColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 12,
}) {
  return _StudioChipsGroup(
    key: ValueKey(id),
    title: title,
    options: options.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
    initialIndex: selectedIndex,
    activeColor: activeColor,
    bgColor: bgColor,
    borderRadius: borderRadius,
  );
}

class _StudioChipsGroup extends StatefulWidget {
  final String title;
  final List<String> options;
  final int initialIndex;
  final Color activeColor;
  final Color bgColor;
  final double borderRadius;
  const _StudioChipsGroup({
    super.key,
    required this.title,
    required this.options,
    required this.initialIndex,
    required this.activeColor,
    required this.bgColor,
    required this.borderRadius,
  });

  @override
  State<_StudioChipsGroup> createState() => _StudioChipsGroupState();
}

class _StudioChipsGroupState extends State<_StudioChipsGroup> {
  late int _selected = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title.isNotEmpty) ...[
            Text(widget.title, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(widget.options.length, (i) {
              final active = i == _selected;
              return ChoiceChip(
                label: Text(widget.options[i], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textPrimary)),
                selected: active,
                selectedColor: widget.activeColor,
                onSelected: (_) => setState(() => _selected = i),
              );
            }),
          ),
        ],
      ),
    );
  }
}

Widget studioActionBar(
  BuildContext context, {
  required String id,
  required String primaryLabel,
  required String secondaryLabel,
  Color primaryColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
  String primaryScreen = '',
  String secondaryScreen = '',
  void Function(String)? onNavigate,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _studioTriggerAction(context, secondaryScreen, secondaryLabel, onNavigate),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: BorderSide(color: primaryColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius - 4)),
            ),
            child: Text(secondaryLabel, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _studioTriggerAction(context, primaryScreen, primaryLabel, onNavigate),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius - 4)),
            ),
            child: Text(primaryLabel, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ),
      ],
    ),
  );
}

// ---------- Native Flutter Material Ready-Made Builders ----------

Widget flutterElevatedButton(
  BuildContext context, {
  required String id,
  required String label,
  Color bgColor = AppColors.primary,
  Color textColor = Colors.white,
  double elevation = 2,
  double borderRadius = 12,
  bool fullWidth = true,
  String iconName = 'check',
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  final btn = ElevatedButton.icon(
    onPressed: () => _studioTriggerAction(context, targetScreen, label, onNavigate),
    icon: Icon(StudioIconHelper.resolve(iconName), size: 17),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    style: ElevatedButton.styleFrom(
      backgroundColor: bgColor,
      foregroundColor: textColor,
      elevation: elevation,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    ),
  );
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: fullWidth ? SizedBox(width: double.infinity, child: btn) : Align(alignment: Alignment.centerLeft, child: btn),
  );
}

Widget flutterOutlinedButton(
  BuildContext context, {
  required String id,
  required String label,
  Color borderColor = AppColors.primary,
  Color textColor = AppColors.primary,
  double borderRadius = 12,
  bool fullWidth = true,
  String iconName = 'arrow_forward',
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  final btn = OutlinedButton.icon(
    onPressed: () => _studioTriggerAction(context, targetScreen, label, onNavigate),
    icon: Icon(StudioIconHelper.resolve(iconName), size: 17),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    style: OutlinedButton.styleFrom(
      foregroundColor: textColor,
      side: BorderSide(color: borderColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    ),
  );
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: fullWidth ? SizedBox(width: double.infinity, child: btn) : Align(alignment: Alignment.centerLeft, child: btn),
  );
}

Widget flutterTextButton(
  BuildContext context, {
  required String id,
  required String label,
  Color textColor = AppColors.primary,
  String iconName = 'info',
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => _studioTriggerAction(context, targetScreen, label, onNavigate),
        icon: Icon(StudioIconHelper.resolve(iconName), size: 17),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        style: TextButton.styleFrom(foregroundColor: textColor),
      ),
    ),
  );
}

Widget flutterCard({
  required String id,
  required String title,
  String subtitle = '',
  double elevation = 1,
  Color bgColor = AppColors.surface,
  Color borderColor = AppColors.border,
  double borderRadius = 16,
  double padding = 16,
}) {
  return Card(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    elevation: elevation,
    color: bgColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: borderColor),
    ),
    child: Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ],
      ),
    ),
  );
}

Widget flutterListTile(
  BuildContext context, {
  required String id,
  required String title,
  String subtitle = '',
  String trailingText = '',
  String iconName = 'info',
  Color iconColor = AppColors.primary,
  Color tileColor = AppColors.surface,
  double borderRadius = 12,
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      tileColor: tileColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: const BorderSide(color: AppColors.border),
      ),
      leading: Icon(StudioIconHelper.resolve(iconName), color: iconColor),
      title: Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)) : null,
      trailing: trailingText.isNotEmpty
          ? Text(trailingText, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: iconColor))
          : const Icon(Icons.chevron_right),
      onTap: () => _studioTriggerAction(context, targetScreen, title, onNavigate),
    ),
  );
}

Widget flutterChip({
  required String id,
  required String label,
  String iconName = 'bolt',
  Color bgColor = AppColors.primarySoft,
  Color textColor = AppColors.primary,
  double borderRadius = 20,
  String variant = 'filled',
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        avatar: Icon(StudioIconHelper.resolve(iconName), size: 16, color: textColor),
        label: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
        backgroundColor: variant == 'outlined' ? Colors.transparent : bgColor,
        side: BorderSide(color: textColor.withAlpha(90)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
      ),
    ),
  );
}

Widget flutterTextField({
  required String id,
  required String label,
  String hintText = '',
  String helperText = '',
  String iconName = 'support',
  bool filled = true,
  Color fillColor = AppColors.surface,
  double borderRadius = 12,
  bool obscureText = false,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText.isNotEmpty ? helperText : null,
        filled: filled,
        fillColor: fillColor,
        prefixIcon: Icon(StudioIconHelper.resolve(iconName), size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(borderRadius)),
      ),
    ),
  );
}

Widget flutterCheckbox({
  required String id,
  required String title,
  String subtitle = '',
  bool defaultValue = true,
  Color activeColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
}) {
  return _FlutterCheckboxTile(
    key: ValueKey(id),
    title: title,
    subtitle: subtitle,
    defaultValue: defaultValue,
    activeColor: activeColor,
    bgColor: bgColor,
    borderRadius: borderRadius,
  );
}

class _FlutterCheckboxTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool defaultValue;
  final Color activeColor;
  final Color bgColor;
  final double borderRadius;
  const _FlutterCheckboxTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.defaultValue,
    required this.activeColor,
    required this.bgColor,
    required this.borderRadius,
  });

  @override
  State<_FlutterCheckboxTile> createState() => _FlutterCheckboxTileState();
}

class _FlutterCheckboxTileState extends State<_FlutterCheckboxTile> {
  late bool _checked = widget.defaultValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: CheckboxListTile(
        value: _checked,
        activeColor: widget.activeColor,
        onChanged: (v) => setState(() => _checked = v ?? false),
        title: Text(widget.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: widget.subtitle.isNotEmpty ? Text(widget.subtitle, style: const TextStyle(fontSize: 11.5)) : null,
      ),
    );
  }
}

Widget flutterSlider({
  required String id,
  required String label,
  double min = 1,
  double max = 10,
  double defaultValue = 8,
  int divisions = 9,
  Color activeColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
}) {
  return _FlutterSliderCard(
    key: ValueKey(id),
    label: label,
    min: min,
    max: max,
    defaultValue: defaultValue,
    divisions: divisions,
    activeColor: activeColor,
    bgColor: bgColor,
    borderRadius: borderRadius,
  );
}

class _FlutterSliderCard extends StatefulWidget {
  final String label;
  final double min;
  final double max;
  final double defaultValue;
  final int divisions;
  final Color activeColor;
  final Color bgColor;
  final double borderRadius;
  const _FlutterSliderCard({
    super.key,
    required this.label,
    required this.min,
    required this.max,
    required this.defaultValue,
    required this.divisions,
    required this.activeColor,
    required this.bgColor,
    required this.borderRadius,
  });

  @override
  State<_FlutterSliderCard> createState() => _FlutterSliderCardState();
}

class _FlutterSliderCardState extends State<_FlutterSliderCard> {
  late double _val = widget.defaultValue.clamp(widget.min, widget.max);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(_val.round().toString(), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: widget.activeColor)),
            ],
          ),
          Slider(
            value: _val,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions > 0 ? widget.divisions : null,
            activeColor: widget.activeColor,
            onChanged: (v) => setState(() => _val = v),
          ),
        ],
      ),
    );
  }
}

Widget flutterLinearProgress({
  required String id,
  String label = '',
  double value = 55,
  bool indeterminate = false,
  Color activeColor = AppColors.primary,
  Color trackColor = AppColors.primarySoft,
  double minHeight = 6,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(minHeight),
          child: LinearProgressIndicator(
            value: indeterminate ? null : (value.clamp(0, 100) / 100.0),
            minHeight: minHeight,
            color: activeColor,
            backgroundColor: trackColor,
          ),
        ),
      ],
    ),
  );
}

Widget flutterCircularProgress({
  required String id,
  String label = '',
  double value = 75,
  bool indeterminate = false,
  Color activeColor = AppColors.primary,
  double size = 28,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: indeterminate ? null : (value.clamp(0, 100) / 100.0),
            strokeWidth: 3.2,
            color: activeColor,
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
        ],
      ],
    ),
  );
}

Widget flutterExpansionTile({
  required String id,
  required String title,
  required String content,
  bool initiallyExpanded = false,
  Color accentColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 14,
}) {
  return studioAccordion(
    id: id,
    title: title,
    content: content,
    expandedByDefault: initiallyExpanded,
    accentColor: accentColor,
    bgColor: bgColor,
    borderRadius: borderRadius,
  );
}

Widget flutterCircleAvatar({
  required String id,
  required String initials,
  required String title,
  String subtitle = '',
  Color bgColor = AppColors.primary,
  Color textColor = Colors.white,
  double radius = 22,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: bgColor,
          child: Text(initials, style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 13)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget flutterContainer({
  required String id,
  required String title,
  String subtitle = '',
  Color bgColor = AppColors.primarySoft,
  Color borderColor = AppColors.primary,
  double borderRadius = 14,
  double padding = 14,
  double elevation = 0,
}) {
  return Container(
    key: ValueKey(id),
    margin: const EdgeInsets.only(bottom: 10),
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor),
      boxShadow: elevation > 0
          ? [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: elevation * 3, offset: Offset(0, elevation))]
          : null,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
        ],
      ],
    ),
  );
}

Widget flutterFab(
  BuildContext context, {
  required String id,
  required String label,
  String iconName = 'add',
  Color bgColor = AppColors.primary,
  Color textColor = Colors.white,
  double borderRadius = 16,
  String targetScreen = '',
  void Function(String)? onNavigate,
}) {
  return Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(
      alignment: Alignment.centerRight,
      child: FloatingActionButton.extended(
        heroTag: id,
        onPressed: () => _studioTriggerAction(context, targetScreen, label, onNavigate),
        backgroundColor: bgColor,
        foregroundColor: textColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        icon: Icon(StudioIconHelper.resolve(iconName), size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    ),
  );
}

Widget flutterSegmented({
  required String id,
  String options = 'Bu gün, Sabah, Həftəlik',
  int selectedIndex = 0,
  Color activeColor = AppColors.primary,
  Color bgColor = AppColors.surface,
  double borderRadius = 12,
}) {
  return _FlutterSegmentedGroup(
    key: ValueKey(id),
    options: options.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
    initialIndex: selectedIndex,
    activeColor: activeColor,
    bgColor: bgColor,
    borderRadius: borderRadius,
  );
}

class _FlutterSegmentedGroup extends StatefulWidget {
  final List<String> options;
  final int initialIndex;
  final Color activeColor;
  final Color bgColor;
  final double borderRadius;
  const _FlutterSegmentedGroup({
    super.key,
    required this.options,
    required this.initialIndex,
    required this.activeColor,
    required this.bgColor,
    required this.borderRadius,
  });

  @override
  State<_FlutterSegmentedGroup> createState() => _FlutterSegmentedGroupState();
}

class _FlutterSegmentedGroupState extends State<_FlutterSegmentedGroup> {
  late int _selected = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final safeOpts = widget.options.isEmpty ? ['Seçim 1', 'Seçim 2'] : widget.options;
    final safeIdx = _selected.clamp(0, safeOpts.length - 1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SegmentedButton<int>(
        segments: List.generate(
          safeOpts.length,
          (i) => ButtonSegment<int>(value: i, label: Text(safeOpts[i], style: const TextStyle(fontSize: 11.5))),
        ),
        selected: {safeIdx},
        onSelectionChanged: (s) {
          if (s.isNotEmpty) setState(() => _selected = s.first);
        },
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: widget.activeColor,
          selectedForegroundColor: Colors.white,
          backgroundColor: widget.bgColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.borderRadius)),
        ),
      ),
    );
  }
}
// @studio-builders-end
