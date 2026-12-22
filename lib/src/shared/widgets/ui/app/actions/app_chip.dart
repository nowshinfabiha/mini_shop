import '../../../../../imports/imports.dart';

/// A selectable / deletable chip with Material and Cupertino styling.
///
/// Usage:
/// ```dart
/// AppChip(
///   label: 'Flutter',
///   selected: true,
///   onSelected: (v) => setState(() => selected = v),
///   onDeleted: () => removeTag('Flutter'),
/// )
/// ```
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.avatar,
    this.onDeleted,
    this.platform,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;
  final VoidCallback? onDeleted;
  final AppPlatformStyle? platform;

  @override
  Widget build(BuildContext context) {
    final useCupertino = platform != null
        ? platform == AppPlatformStyle.cupertino
        : context.isCupertinoUi;
    final cs = context.colors;

    final labelColor = selected ? cs.onSecondaryContainer : cs.onSurface;
    final labelStyle = context.textTheme.labelMedium?.copyWith(
          color: labelColor,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ) ??
        TextStyle(
          color: labelColor,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );

    if (!useCupertino) {
      if (onDeleted != null || onSelected == null) {
        return InputChip(
          label: Text(label, style: labelStyle),
          labelStyle: labelStyle,
          avatar: avatar,
          selected: selected,
          onSelected: onSelected,
          onDeleted: onDeleted,
          deleteIconColor: cs.onSurfaceVariant,
          backgroundColor: cs.surfaceContainerLow,
          selectedColor: cs.secondaryContainer,
          checkmarkColor: cs.onSecondaryContainer,
          shape: const StadiumBorder(),
          side: BorderSide(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        );
      }

      return FilterChip(
        label: Text(label, style: labelStyle),
        labelStyle: labelStyle,
        avatar: avatar,
        selected: selected,
        onSelected: onSelected,
        backgroundColor: cs.surfaceContainerLow,
        selectedColor: cs.secondaryContainer,
        checkmarkColor: cs.onSecondaryContainer,
        shape: const StadiumBorder(),
        side: BorderSide(
          color: selected ? cs.secondary : cs.outlineVariant,
        ),
      );
    }

    final bg = selected ? cs.secondaryContainer : cs.surfaceContainerLow;

    return GestureDetector(
      onTap: onSelected == null ? null : () => onSelected!(!selected),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.decelerate,
        padding: EdgeInsets.only(
          left: avatar != null ? AppSpacing.xs : AppSpacing.md,
          right: onDeleted != null ? AppSpacing.xs : AppSpacing.md,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppBorders.full,
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatar != null) ...[
              SizedBox(
                width: 24,
                height: 24,
                child: ClipOval(child: avatar),
              ),
              SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
            if (onDeleted != null) ...[
              SizedBox(width: AppSpacing.xs),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size.square(28),
                onPressed: onDeleted,
                child: Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
