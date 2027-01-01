// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../foundations/motion.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'labels.dart' show ContrastTag;
import 'navigation.dart' show ContrastActionBar;

// One selection grammar for every control below:
//   • what you chose (chips, segments, options, cards, checkboxes, radios)
//     is a 1.5dp ink outline, never a solid fill. Chips, segments and
//     checkboxes take the pale fill; cards and rows stay white;
//   • what is measured or set (sliders, switches on, meters) is solid ink;
//   • where you are (the navigation pill) and the one primary action are the
//     only other solid shapes on a screen.

Widget? _subtitle(BuildContext context, String? text) => text == null
    ? null
    : Text(
        text,
        style: context.type.bodyMedium.copyWith(
          color: context.colors.textSecondary,
        ),
      );

/// A labelled checkbox; the whole row is the tap target.
///
/// Use for: independent yes/no choices, multi-select lists, agreeing to
/// terms. Don't use for: settings that apply immediately (use
/// [ContrastSwitch]) or one-of-many (use [ContrastRadioGroup]).
///
/// States: unchecked (2dp [ContrastColors.borderStrong] box), checked (an
/// ink outline and tick on [ContrastColors.surfaceSelected], never a solid
/// square), indeterminate (dash, with [tristate]), disabled, focused, and
/// [error] (2dp border + message).
///
/// Tokens: [ContrastRadius.xs], [ContrastStroke.strong],
/// [ContrastColors.borderSelected], [ContrastColors.surfaceSelected].
class ContrastCheckbox extends StatelessWidget {
  /// A checkbox row reading [label].
  const ContrastCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.tristate = false,
    this.error,
  });

  /// The visible label.
  final String label;

  /// Checked, unchecked, or null (indeterminate, needs [tristate]).
  final bool? value;

  /// Called with the new value. Null disables the row.
  final ValueChanged<bool?>? onChanged;

  /// Optional supporting text under the label.
  final String? description;

  /// Allows the null (indeterminate) state, for "select all".
  final bool tristate;

  /// An error message ("Accept the terms to continue").
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final err = error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: value,
          onChanged: onChanged,
          tristate: tristate,
          isError: err != null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: _subtitle(context, description),
          side: err == null
              ? null
              : BorderSide(color: c.status, width: ContrastStroke.strong),
        ),
        if (err != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ContrastSpace.md,
              bottom: ContrastSpace.sm,
            ),
            child: Row(
              children: [
                ContrastIcon(
                  ContrastIcons.error,
                  size: ContrastSize.iconXs,
                  color: c.status,
                ),
                ContrastSpace.gapXs,
                Expanded(
                  child: Text(
                    err,
                    style: context.type.bodySmall.emphasized.copyWith(
                      color: c.status,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One choice in a [ContrastRadioGroup] or [ContrastSegmentedControl].
@immutable
class ContrastOption<T> {
  /// A choice with a [value] and a visible [label].
  const ContrastOption({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.enabled = true,
  });

  /// The value reported when chosen.
  final T value;

  /// The visible label.
  final String label;

  /// Optional supporting text (radio groups and option tiles).
  final String? description;

  /// Optional icon (segmented controls and option tiles).
  final ContrastIconData? icon;

  /// Whether this option can be chosen.
  final bool enabled;
}

/// A group of radio buttons: exactly one of a short list.
///
/// Use for: 2–6 mutually exclusive options that all need to be seen
/// (delivery speed, payment method). Don't use for: long lists (use a
/// menu or a list screen) or switching views (use
/// [ContrastSegmentedControl] or [ContrastTabBar]).
///
/// States: unselected (2dp ring), selected (solid dot in
/// [ContrastColors.selected]), disabled, focused.
///
/// Tokens: [ContrastColors.selected], [ContrastColors.borderStrong],
/// [ContrastSize.minTouch].
class ContrastRadioGroup<T> extends StatelessWidget {
  /// A radio group over [options].
  const ContrastRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
  });

  /// The choices.
  final List<ContrastOption<T>> options;

  /// The chosen value, or null for none yet.
  final T? value;

  /// Called with the new value. Null disables the group.
  final ValueChanged<T?>? onChanged;

  /// An optional group label (the question being answered).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return Semantics(
      container: true,
      label: label,
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (v) => change?.call(v),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: ContrastSpace.xs,
                ),
                child: ExcludeSemantics(
                  child: Text(label!, style: context.type.titleSmall),
                ),
              ),
            for (final o in options)
              RadioListTile<T>(
                value: o.value,
                enabled: change != null && o.enabled,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  o.label,
                  style: o.value == value
                      ? const TextStyle(fontWeight: ContrastWeight.semibold)
                      : null,
                ),
                subtitle: _subtitle(context, o.description),
              ),
          ],
        ),
      ),
    );
  }
}

/// A labelled on/off switch; the whole row is the tap target.
///
/// Use for: settings that take effect immediately (notifications, dark
/// mode). Don't use for: choices confirmed later with a Save button (use
/// [ContrastCheckbox]).
///
/// Anatomy: a 52 × 32dp pill track at the row's end. States: off (2dp
/// outlined track, small grey thumb at the start), on (solid
/// [ContrastColors.selected] track, a larger thumb at the end carrying a
/// Hugeicons check — on is never shown by fill alone), disabled, focused.
/// The thumb moves to the start/end, so it mirrors in RTL.
///
/// Tokens: [ContrastColors.selected], [ContrastStroke.strong],
/// [ContrastRadius.control], [ContrastSize.minTouch].
class ContrastSwitch extends StatelessWidget {
  /// A switch row reading [label].
  const ContrastSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.icon,
  });

  /// The visible label: the setting's name, not "Enable X".
  final String label;

  /// On or off.
  final bool value;

  /// Called with the new value. Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// Optional supporting text.
  final String? description;

  /// Optional leading icon.
  final ContrastIconData? icon;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: change != null,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          enabled: change != null,
          leading: icon == null
              ? null
              : ContrastIcon(icon!, color: context.colors.textSecondary),
          title: Text(label),
          subtitle: _subtitle(context, description),
          trailing: _SwitchTrack(value: value, enabled: change != null),
          onTap: change == null ? null : () => change(!value),
        ),
      ),
    );
  }
}

/// The pill track and thumb of [ContrastSwitch].
class _SwitchTrack extends StatelessWidget {
  const _SwitchTrack({required this.value, required this.enabled});

  final bool value;
  final bool enabled;

  static const double _width = 52;
  static const double _height = 32;
  static const double _thumbOn = ContrastSpace.xl;
  static const double _thumbOff = ContrastSpace.lg;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    final track = !enabled
        ? (value ? c.actionDisabled : c.surface)
        : value
        ? c.selected
        : c.surface;
    final rim = !enabled
        ? c.borderDisabled
        : value
        ? c.selected
        : c.borderStrong;
    final thumb = !enabled
        ? (value ? c.onActionDisabled : c.borderDisabled)
        : value
        ? c.onSelected
        : c.borderStrong;
    final size = value ? _thumbOn : _thumbOff;
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: duration,
        curve: ContrastMotion.standard,
        width: _width,
        height: _height,
        padding: const EdgeInsets.all(ContrastSpace.xs),
        decoration: ShapeDecoration(
          color: track,
          shape: StadiumBorder(
            side: BorderSide(color: rim, width: ContrastStroke.strong),
          ),
        ),
        child: AnimatedAlign(
          duration: duration,
          curve: ContrastMotion.standard,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: duration,
            curve: ContrastMotion.standard,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: thumb,
              shape: ContrastShape.circle,
            ),
            child: value
                ? ContrastIcon(
                    ContrastIcons.check,
                    size: ContrastSize.iconXs,
                    color: enabled ? c.selected : c.actionDisabled,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// The behaviour of a [ContrastChip].
enum ContrastChipKind {
  /// Toggles a filter on and off; shows a check when on. Many can be on.
  filter,

  /// One of a set (like a radio), for compact single choice.
  choice,

  /// Represents an entered value (a recipient, a tag) with a remove button.
  input,
}

/// A compact chip for filters, choices and entered values.
///
/// Use for: filters above a list, compact single choice, entered tokens.
/// Don't use for: primary actions (use [ContrastButton]), a search to run
/// (use [ContrastSuggestionChip]) or static labels (use [ContrastTag]).
///
/// States: unselected (white, 1dp edge), selected
/// ([ContrastColors.surfaceSelected] with a 1.5dp ink outline and a check),
/// disabled, focused (a ring hugging the pill), pressed. Choosing a chip
/// never changes its width, so a row of chips never jumps.
///
/// Anatomy: a 32dp pill ([ContrastShape.pill]) in a 48dp target, with an
/// optional 18dp icon that becomes a check; input chips end in a remove
/// button. Lay several out in a [ContrastChipGroup].
///
/// Tokens: [ContrastSize.chip], [ContrastRadius.control],
/// [ContrastColors.surfaceSelected], [ContrastStroke.selected],
/// [ContrastTypography.labelLarge], [ContrastSize.minTouch] (hit area).
class ContrastChip extends StatelessWidget {
  /// A chip reading [label].
  const ContrastChip({
    super.key,
    required this.label,
    this.kind = ContrastChipKind.filter,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.icon,
    this.elevated = false,
  });

  /// The visible label.
  final String label;

  /// The behaviour.
  final ContrastChipKind kind;

  /// Whether the chip is on.
  final bool selected;

  /// Called with the new state (filter/choice). Null disables the chip. A
  /// chosen choice chip stays chosen when tapped again.
  final ValueChanged<bool>? onSelected;

  /// Called when the remove button is pressed (input chips).
  final VoidCallback? onDeleted;

  /// An optional leading icon; a check takes its place while selected.
  final ContrastIconData? icon;

  /// Lifts the chip one step with no outline, for chips over a map or photo.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final input = kind == ContrastChipKind.input;
    final enabled = onSelected != null || onDeleted != null;
    final fg = !enabled
        ? c.onActionDisabled
        : selected
        ? c.onSurfaceSelected
        : c.textPrimary;
    final check = ContrastIcon(
      ContrastIcons.check,
      size: ContrastSize.iconControl,
      color: fg,
    );
    final Widget? avatar = icon == null
        ? null
        : selected && !input
        ? check
        : ContrastIcon(
            icon!,
            size: ContrastSize.iconControl,
            color: enabled ? c.textSecondary : fg,
          );
    Widget text = Text(label);
    // Without an icon the check joins the label, and the resting chip holds
    // its room as padding.
    if (icon == null && !input) {
      text = selected
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                check,
                ContrastSpace.gapXs,
                Flexible(child: text),
              ],
            )
          : Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: (ContrastSize.iconControl + ContrastSpace.xs) / 2,
              ),
              child: text,
            );
    }
    final change = onSelected;
    final ValueChanged<bool>? pick = change == null
        ? null
        : (v) {
            if (kind == ContrastChipKind.choice && !v) return;
            HapticFeedback.selectionClick();
            change(v);
          };
    return ContrastFocusHost(
      inset: _chipInset,
      builder: (context, node) => RawChip(
        label: text,
        labelStyle: context.type.labelLarge.copyWith(color: fg),
        // The chosen outline is half a dp thicker: the resting chip makes up
        // for it, or a row of chips would shift by 1dp on every tap.
        labelPadding: EdgeInsets.symmetric(
          horizontal:
              ContrastSpace.sm +
              (selected || elevated
                  ? 0
                  : ContrastStroke.selected - ContrastStroke.hairline),
        ),
        selected: selected,
        isEnabled: enabled,
        onSelected: pick,
        onDeleted: input ? onDeleted : null,
        deleteIcon: ContrastIcon(
          ContrastIcons.close,
          size: ContrastSize.iconXs,
          color: fg,
        ),
        deleteButtonTooltipMessage: 'Remove $label',
        avatar: avatar,
        focusNode: node,
        side: elevated ? BorderSide.none : null,
        elevation: elevated ? ContrastElevation.onImage : null,
        shadowColor: elevated ? c.shadow : null,
      ),
    );
  }
}

/// How far a 32dp chip sits inside its 48dp target, above and below.
const _chipInset = EdgeInsets.symmetric(
  vertical: (ContrastSize.minTouch - ContrastSize.chip) / 2,
);

/// A tappable suggestion: a search to run instead of typing it.
///
/// Use for: recent and popular searches, suggested prompts. Don't use for:
/// filters (use [ContrastChip]), product options (use [ContrastOptionChip])
/// or actions that change data (use [ContrastButton]). It is never selected.
///
/// Anatomy: a white 32dp pill with a 1dp edge in a 48dp target and an
/// optional 18dp icon: a clock for recent, a magnifier for popular.
///
/// Tokens: [ContrastSize.chip], [ContrastSize.iconControl],
/// [ContrastColors.borderStrong], [ContrastTypography.labelLarge].
class ContrastSuggestionChip extends StatelessWidget {
  /// A suggestion reading [label].
  const ContrastSuggestionChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// A recent search: a clock before the term.
  const ContrastSuggestionChip.recent({
    super.key,
    required this.label,
    required this.onPressed,
  }) : icon = ContrastIcons.time;

  /// A popular search: a magnifier before the term.
  const ContrastSuggestionChip.popular({
    super.key,
    required this.label,
    required this.onPressed,
  }) : icon = ContrastIcons.search;

  /// The suggestion.
  final String label;

  /// Runs it.
  final VoidCallback onPressed;

  /// What kind of suggestion it is.
  final ContrastIconData? icon;

  @override
  Widget build(BuildContext context) => ContrastFocusHost(
    inset: _chipInset,
    builder: (context, node) => RawChip(
      label: Text(label),
      avatar: icon == null
          ? null
          : ContrastIcon(
              icon!,
              size: ContrastSize.iconControl,
              color: context.colors.textSecondary,
            ),
      focusNode: node,
      onPressed: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
    ),
  );
}

/// Chips in wrapping rows, 8dp apart across and down.
///
/// Use for: laying out [ContrastChip]s and [ContrastSuggestionChip]s that
/// wrap. Don't use for: one row that scrolls sideways (use a horizontal
/// list).
///
/// Each chip keeps its 48dp target, which reaches 8dp above and below the
/// pill; the run spacing takes that back, so rows don't sit 24dp apart.
///
/// Tokens: [ContrastSpace.sm], [ContrastSize.minTouch], [ContrastSize.chip].
class ContrastChipGroup extends StatelessWidget {
  /// Lays out [children] in rows.
  const ContrastChipGroup({super.key, required this.children});

  /// The chips, in order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ContrastSpace.sm,
    runSpacing: ContrastSpace.sm - (ContrastSize.minTouch - ContrastSize.chip),
    children: children,
  );
}

/// A pill track of 2–4 segments; exactly one is selected.
///
/// Use for: switching a view or mode in place (List / Map, Day / Week /
/// Month, Upcoming / Past). Don't use for: navigation between pages (use
/// [ContrastBottomNav]), more than 4 options (use chips) or form answers
/// (use [ContrastRadioGroup]).
///
/// Anatomy: a 40dp [ContrastColors.surface] track with a 1dp edge, centred
/// in a 48dp row; the selected segment is a 32dp pill, drawn like a chosen
/// chip ([ContrastColors.surfaceSelected] with a 1.5dp ink outline), which
/// slides to the chosen segment (instant under reduce motion). States:
/// unselected, selected (the label keeps its weight), disabled, focused
/// (ring following the segment), pressed. Each segment's hit area spans the
/// full 48dp height. Labels stay on one line and ellipsize.
///
/// Tokens: [ContrastColors.surfaceSelected], [ContrastColors.borderSelected],
/// [ContrastStroke.selected], [ContrastSize.controlSm],
/// [ContrastSize.chip], [ContrastTypography.labelLarge],
/// [ContrastMotion.spring].
class ContrastSegmentedControl<T> extends StatelessWidget {
  /// A segmented control over [segments].
  const ContrastSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = true,
  });

  /// The segments (2–4).
  final List<ContrastOption<T>> segments;

  /// The selected value.
  final T selected;

  /// Called with the new value. Null disables the control.
  final ValueChanged<T>? onChanged;

  /// Whether to fill the available width (otherwise 96dp per segment).
  final bool expand;

  static const double _trackInset =
      (ContrastSize.minTouch - ContrastSize.controlSm) / 2;
  static const double _pillInset =
      (ContrastSize.controlSm - ContrastSize.chip) / 2;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final off = onChanged == null;
    final n = segments.length;
    final index = segments.indexWhere((s) => s.value == selected);
    final control = SizedBox(
      height: ContrastSize.minTouch,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: _trackInset),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.surface,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: off ? c.borderDisabled : c.borderStrong,
                  ),
                ),
              ),
            ),
          ),
          if (index >= 0)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: _trackInset + _pillInset,
                horizontal: _pillInset,
              ),
              child: ContrastSpringBuilder(
                value: index.toDouble(),
                builder: (context, at, pill) => Align(
                  alignment: AlignmentDirectional(
                    n == 1 ? 0 : 2 * at.clamp(0, n - 1) / (n - 1) - 1,
                    0,
                  ),
                  child: pill,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: DecoratedBox(
                    key: const ValueKey('segment-pill'),
                    decoration: ShapeDecoration(
                      color: off ? c.actionDisabled : c.surfaceSelected,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: off ? c.borderDisabled : c.borderSelected,
                          width: ContrastStroke.selected,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < n; i++)
                Expanded(child: _segment(context, segments[i], i == index)),
            ],
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: expand
          ? control
          : SizedBox(width: n * ContrastSize.minTouch * 2, child: control),
    );
  }

  Widget _segment(BuildContext context, ContrastOption<T> s, bool on) {
    final c = context.colors;
    final change = onChanged;
    final enabled = change != null && s.enabled;
    final fg = !enabled
        ? (on ? c.onActionDisabled : c.textDisabled)
        : on
        ? c.onSurfaceSelected
        : c.textPrimary;
    void pick() {
      if (on) return;
      HapticFeedback.selectionClick();
      change?.call(s.value);
    }

    return Semantics(
      button: true,
      selected: on,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      label: s.label,
      excludeSemantics: true,
      onTap: enabled ? pick : null,
      child: ContrastFocusHost(
        inset: const EdgeInsets.symmetric(
          vertical: _trackInset + _pillInset,
          horizontal: _pillInset,
        ),
        // contrast-ignore: raw-gesture — semantics are set above.
        builder: (context, node) => InkWell(
          focusNode: node,
          customBorder: ContrastShape.pill,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onTap: enabled ? pick : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (s.icon != null) ...[
                  ContrastIcon(
                    s.icon!,
                    size: ContrastSize.iconControl,
                    color: fg,
                  ),
                  ContrastSpace.gapXs,
                ],
                Flexible(
                  // Same size and weight either way: only the pill marks the
                  // choice, so labels never shift.
                  child: Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.labelLarge.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A quantity stepper: minus, the value, plus.
///
/// Use for: small integer quantities (items in a basket, guests, seats).
/// Don't use for: large or precise numbers (use a numeric
/// [ContrastTextField]) or continuous values (use [ContrastSlider]).
///
/// Anatomy: two outlined 40dp discs (36dp when [compact]) in 48dp targets
/// around the value. Minus is always on the left and plus on the right, in
/// both reading directions, like a number line. States: idle, at [min]
/// (minus disabled), at [max] (plus disabled), disabled. With a [min] of 0
/// the minus at 1 is a bin: that tap removes the item. Screen readers get an
/// adjustable value with increase and decrease actions.
///
/// Tokens: [ContrastSize.iconButton], [ContrastSize.controlCompact],
/// [ContrastSize.stepperValue], [ContrastTypography.titleMedium] (tabular
/// figures), [ContrastColors.borderStrong].
class ContrastQuantityStepper extends StatelessWidget {
  /// A stepper for [value] between [min] and [max].
  const ContrastQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.compact = false,
  });

  /// The current value.
  final int value;

  /// Called with the new value. Null disables the stepper.
  final ValueChanged<int>? onChanged;

  /// What is being counted ("Quantity", "Adults").
  final String semanticLabel;

  /// The lowest value. At 0, the last minus removes the item.
  final int min;

  /// The highest value.
  final int max;

  /// The increment.
  final int step;

  /// Smaller discs for tight rows such as [ContrastActionBar].
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final canDec = change != null && value - step >= min;
    final canInc = change != null && value + step <= max;
    final removes = min == 0 && value == step;
    VoidCallback? go(bool can, int next) => !can
        ? null
        : () {
            HapticFeedback.lightImpact();
            change!(next);
          };
    return Semantics(
      label: semanticLabel,
      value: ContrastFormat.number(value),
      increasedValue: canInc ? ContrastFormat.number(value + step) : null,
      decreasedValue: canDec ? ContrastFormat.number(value - step) : null,
      onIncrease: canInc ? () => change(value + step) : null,
      onDecrease: canDec ? () => change(value - step) : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Minus left, plus right in both directions, like a number line.
        // contrast-ignore: hard-coded-direction — see above.
        textDirection: TextDirection.ltr,
        children: [
          ContrastIconButton(
            icon: removes ? ContrastIcons.delete : ContrastIcons.remove,
            semanticLabel: removes
                ? 'Remove $semanticLabel'
                : 'Decrease $semanticLabel',
            variant: ContrastIconButtonVariant.outlined,
            compact: compact,
            onPressed: go(canDec, value - step),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: ContrastSize.stepperValue,
            ),
            child: ExcludeSemantics(
              child: Text(
                ContrastFormat.number(value),
                textAlign: TextAlign.center,
                style: context.type.titleMedium.tabular.copyWith(
                  color: change == null
                      ? context.colors.textDisabled
                      : context.colors.textPrimary,
                ),
              ),
            ),
          ),
          ContrastIconButton(
            icon: ContrastIcons.add,
            semanticLabel: 'Increase $semanticLabel',
            variant: ContrastIconButtonVariant.outlined,
            compact: compact,
            onPressed: go(canInc, value + step),
          ),
        ],
      ),
    );
  }
}

/// A labelled slider for a value in a range.
///
/// Use for: approximate values where the relative position matters
/// (volume, price range ceiling, radius). Don't use for: exact values (use
/// a numeric field) or few discrete options (use [ContrastSegmentedControl]).
///
/// Anatomy: [label] and the formatted current value above a fully rounded
/// 4dp track with a round thumb (the pill language). States: idle,
/// dragging (pill value bubble), disabled, focused (arrow keys).
///
/// Tokens: [ContrastColors.selected] (active track and thumb),
/// [ContrastColors.borderSubtle] (inactive track),
/// [ContrastSize.progressTrack].
class ContrastSlider extends StatelessWidget {
  /// A slider for [value] between [min] and [max].
  const ContrastSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.format,
  });

  /// The visible label.
  final String label;

  /// The current value.
  final double value;

  /// Called while dragging. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Optional number of discrete steps.
  final int? divisions;

  /// Formats the value for display and screen readers.
  final String Function(double value)? format;

  @override
  Widget build(BuildContext context) {
    final fmt = format ?? (v) => ContrastFormat.number(v, decimals: 0);
    final shown = fmt(value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: ContrastSpace.sm,
            children: [
              Text(label, style: context.type.titleSmall),
              Text(shown, style: context.type.bodyMedium.tabular),
            ],
          ),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: shown,
          semanticFormatterCallback: (v) => '$label ${fmt(v)}',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// A labelled range slider with its bounds written out in words.
///
/// Use for: a price or number range in a filter. Don't use for: one value
/// (use [ContrastSlider]) or a few fixed bands (use [ContrastChip]).
///
/// Anatomy: [label] and "20 to 80" on one line, above a 4dp track with two
/// round thumbs. Words, not a dash, so the range reads the same in RTL.
/// States: idle, dragging (value bubbles), disabled, focused.
///
/// Tokens: [ContrastColors.selected], [ContrastColors.borderSubtle],
/// [ContrastSize.progressTrack], [ContrastTypography.labelLarge].
class ContrastRangeSlider extends StatelessWidget {
  /// A slider for [values] between [min] and [max].
  const ContrastRangeSlider({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    required this.min,
    required this.max,
    this.divisions,
    this.format,
    this.rangeLabel,
  });

  /// The visible label.
  final String label;

  /// The chosen range.
  final RangeValues values;

  /// Called while dragging. Null disables the slider.
  final ValueChanged<RangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Optional number of discrete steps.
  final int? divisions;

  /// Formats a bound for display and screen readers.
  final String Function(double value)? format;

  /// Writes the whole range; "20 to 80" by default. Pass your own to
  /// localise it.
  final String Function(String start, String end)? rangeLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final fmt = format ?? (v) => ContrastFormat.number(v, decimals: 0);
    final from = fmt(values.start);
    final to = fmt(values.end);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: ContrastSpace.md,
          children: [
            Text(label, style: t.labelLarge),
            Text(
              rangeLabel?.call(from, to) ?? '$from to $to',
              style: t.labelLarge.tabular.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        RangeSlider(
          values: values,
          min: min,
          max: max,
          divisions: divisions,
          labels: RangeLabels(from, to),
          semanticFormatterCallback: (v) => '$label ${fmt(v)}',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// The radio mark: a 2dp ring, with an ink dot when chosen.
///
/// Use for: the mark inside an option tile or card of your own. Don't use
/// for: a control by itself — use [ContrastOptionTile] or
/// [ContrastRadioGroup], which carry the tap and the semantics.
///
/// Tokens: [ContrastSize.selectionBox], [ContrastStroke.strong],
/// [ContrastColors.borderStrong], [ContrastColors.borderSelected].
class ContrastRadio extends StatelessWidget {
  /// A radio mark.
  const ContrastRadio({
    super.key,
    required this.selected,
    this.size = ContrastSize.selectionBox,
  });

  /// Whether it is chosen.
  final bool selected;

  /// The ring's diameter: 20 in a tile, 28 as a card's only mark.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = ContrastMotion.of(context, ContrastMotion.fast);
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: duration,
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surface,
          border: Border.all(
            color: selected ? c.borderSelected : c.borderStrong,
            width: ContrastStroke.strong,
          ),
        ),
        child: AnimatedScale(
          scale: selected ? 1 : 0,
          duration: duration,
          child: Container(
            width: size / 2,
            height: size / 2,
            decoration: BoxDecoration(
              color: c.borderSelected,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// The shell every chosen row or card shares: white either way, a 1dp edge at
/// rest, the 1.5dp ink outline when chosen (painted over the content, so
/// nothing moves), a ring on keyboard focus.
class _ChoiceShell extends StatelessWidget {
  const _ChoiceShell({
    required this.selected,
    required this.shape,
    required this.onTap,
    required this.child,
    this.fill,
  });

  final bool selected;
  final RoundedRectangleBorder shape;
  final VoidCallback? onTap;
  final Widget child;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tap = onTap;
    return ContrastFocusHost(
      shape: shape,
      builder: (context, node) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: shape.copyWith(
            side: selected
                ? BorderSide(
                    color: c.borderSelected,
                    width: ContrastStroke.selected,
                  )
                : BorderSide(color: c.borderStrong),
          ),
        ),
        child: Material(
          color: fill ?? c.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          // contrast-ignore: raw-gesture — the callers set the semantics.
          child: InkWell(
            focusNode: node,
            onTap: tap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    tap();
                  },
            child: child,
          ),
        ),
      ),
    );
  }
}

/// One simple option in a single choice: a row with a radio at its end.
///
/// Use for: one of a few options (a delivery date, a payment method). Don't
/// use for: rich options with a picture (use [ContrastSelectCard]), a plain
/// form question (use [ContrastRadioGroup]) or many short labels (use
/// [ContrastChip]).
///
/// Anatomy: an optional icon, [title] over [subtitle], an optional
/// [trailing] (a price) and the radio; at least 56dp tall. White either way:
/// the 1.5dp ink outline and the radio mark the choice. States: resting,
/// selected, disabled (dimmed), focused, pressed.
///
/// Tokens: [ContrastRadius.container], [ContrastStroke.selected],
/// [ContrastSize.listOneLine], [ContrastTypography.labelLarge],
/// [ContrastOpacity.unavailable].
class ContrastOptionTile extends StatelessWidget {
  /// An option reading [title].
  const ContrastOptionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.trailing,
  });

  /// What this option is.
  final String title;

  /// Whether it is the current choice.
  final bool selected;

  /// Chooses it. Null makes it unavailable.
  final VoidCallback? onTap;

  /// The supporting line.
  final String? subtitle;

  /// A leading glyph, for options that differ in kind.
  final ContrastIconData? icon;

  /// A widget before the radio: a price, a tag.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: true,
      child: Opacity(
        opacity: onTap == null ? ContrastOpacity.unavailable : 1,
        child: _ChoiceShell(
          selected: selected,
          onTap: onTap,
          shape: ContrastShape.container as RoundedRectangleBorder,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ContrastSize.listOneLine,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ContrastSpace.lg,
                vertical: ContrastSpace.md,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    ContrastIcon(
                      icon!,
                      color: selected ? c.textPrimary : c.textSecondary,
                    ),
                    ContrastSpace.gapMd,
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: t.labelLarge),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: t.bodySmall.copyWith(color: c.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[ContrastSpace.gapMd, trailing!],
                  ContrastSpace.gapMd,
                  ContrastRadio(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One rich option in a single choice: a radio, a picture, a title.
///
/// Use for: choosing between things that need a picture and a line or two (a
/// seller, a plan, an address). Don't use for: simple options (use
/// [ContrastOptionTile]).
///
/// Anatomy: a 28dp radio at the start, [leading] (an avatar or thumbnail),
/// [title] over [subtitle] and an optional [tag], and an optional info
/// button at the end that opens the details. White either way: the 1.5dp
/// outline and the radio mark the choice.
///
/// Tokens: [ContrastRadius.card], [ContrastStroke.selected],
/// [ContrastTypography.titleMedium], [ContrastTypography.bodySmall].
class ContrastSelectCard extends StatelessWidget {
  /// A rich option reading [title].
  const ContrastSelectCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.tag,
    this.onInfo,
    this.infoLabel = 'Details',
  });

  /// What this option is.
  final String title;

  /// Whether it is the current choice.
  final bool selected;

  /// Chooses it.
  final VoidCallback? onTap;

  /// An avatar or thumbnail.
  final Widget? leading;

  /// The supporting line.
  final String? subtitle;

  /// Usually a [ContrastTag], under the subtitle.
  final Widget? tag;

  /// Opens the full details.
  final VoidCallback? onInfo;

  /// Names the info button.
  final String infoLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: true,
      child: _ChoiceShell(
        selected: selected,
        onTap: onTap,
        shape: ContrastShape.card as RoundedRectangleBorder,
        child: Padding(
          padding: const EdgeInsets.all(ContrastSpace.lg),
          // The radio leads and the info button ends the row, so two targets
          // never sit side by side.
          child: Row(
            children: [
              ContrastRadio(selected: selected, size: ContrastSize.iconFeature),
              ContrastSpace.gapMd,
              if (leading != null) ...[leading!, ContrastSpace.gapMd],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMedium.emphasized,
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: ContrastSpace.xs,
                        ),
                        child: Text(
                          subtitle!,
                          style: t.bodySmall.copyWith(color: c.textSecondary),
                        ),
                      ),
                    if (tag != null) ...[ContrastSpace.gapSm, tag!],
                  ],
                ),
              ),
              if (onInfo != null) ...[
                ContrastSpace.gapSm,
                ContrastIconButton(
                  icon: ContrastIcons.info,
                  semanticLabel: infoLabel,
                  onPressed: onInfo,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One option of a product: a size, a volume, a length.
///
/// Use for: picking a variant on a product page. Don't use for: filters (use
/// [ContrastChip]).
///
/// Anatomy: a rounded box, at least 48dp square, with the [label] and an
/// optional [detail] under it (its price). States: resting, selected (pale
/// fill and a 1.5dp outline), sold out ([available] false: struck through,
/// announced, not tappable), focused, pressed.
///
/// Tokens: [ContrastRadius.container], [ContrastColors.surfaceSelected],
/// [ContrastStroke.selected], [ContrastSize.minTouch].
class ContrastOptionChip extends StatelessWidget {
  /// An option reading [label].
  const ContrastOptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.available = true,
    this.soldOutLabel = 'sold out',
  });

  /// The option.
  final String label;

  /// Whether it is the current choice.
  final bool selected;

  /// Chooses it.
  final VoidCallback onTap;

  /// A second line, such as the option's price.
  final String? detail;

  /// Whether it can be chosen.
  final bool available;

  /// What screen readers add when it is not [available].
  final String soldOutLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final on = selected && available;
    return Semantics(
      container: true,
      button: true,
      selected: on,
      enabled: available,
      inMutuallyExclusiveGroup: true,
      label: [
        label,
        if (detail != null) detail!,
        if (!available) soldOutLabel,
      ].join(', '),
      onTap: available ? onTap : null,
      excludeSemantics: true,
      child: _ChoiceShell(
        selected: on,
        onTap: available ? onTap : null,
        shape: ContrastShape.container as RoundedRectangleBorder,
        fill: on ? c.surfaceSelected : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: ContrastSize.minTouch,
            minHeight: ContrastSize.minTouch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ContrastSpace.lg,
              vertical: ContrastSpace.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: t.labelLarge.copyWith(
                    color: available ? c.textPrimary : c.textDisabled,
                    decoration: available ? null : TextDecoration.lineThrough,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: t.bodySmall.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An optional paid extra at checkout: one checkbox card, off by default.
///
/// Use for: an add-on on a payment page (gift wrap, insurance). Don't use
/// for: a choice between options (use [ContrastOptionTile]) or a free
/// setting (use [ContrastSwitch]).
///
/// A tap anywhere calls [onTap], which toggles the extra or opens its
/// options; the checkbox only shows the result. Write both states: the offer
/// and its starting price while off, what was added and its full price once
/// on. Ticked, the card stays white and takes the 1.5dp outline.
///
/// Tokens: [ContrastRadius.card], [ContrastStroke.selected],
/// [ContrastSize.thumbSm], [ContrastTypography.titleSmall].
class ContrastAddOnCard extends StatelessWidget {
  /// An extra reading [title] and [price].
  const ContrastAddOnCard({
    super.key,
    required this.title,
    required this.price,
    required this.value,
    required this.onTap,
    this.unit,
    this.image,
  });

  /// The offer while off, what was added once on.
  final String title;

  /// Its price, already formatted.
  final String price;

  /// Whether it is added.
  final bool value;

  /// Toggles it, or opens its options.
  final VoidCallback? onTap;

  /// What the price covers ("per item").
  final String? unit;

  /// A photo of the extra.
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      container: true,
      button: true,
      checked: value,
      enabled: onTap != null,
      child: _ChoiceShell(
        selected: value,
        onTap: onTap,
        shape: ContrastShape.card as RoundedRectangleBorder,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ContrastSpace.xs,
            ContrastSpace.md,
            ContrastSpace.lg,
            ContrastSpace.md,
          ),
          child: Row(
            children: [
              _CheckMark(value: value),
              ContrastSpace.gapXs,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleSmall.emphasized),
                    const SizedBox(height: ContrastSpace.xxs),
                    Text.rich(
                      TextSpan(
                        text: price,
                        style: t.bodySmall.emphasized.tabular,
                        children: [
                          if (unit != null)
                            TextSpan(
                              text: ' · $unit',
                              style: t.bodySmall.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (image != null) ...[
                ContrastSpace.gapMd,
                ClipRRect(
                  borderRadius: ContrastRadius.containerAll,
                  child: Image(
                    image: image!,
                    width: ContrastSize.thumbSm,
                    height: ContrastSize.thumbSm,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A checkbox that only shows a state; the row around it is the control.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeFocus(
      child: ExcludeSemantics(
        child: Checkbox(value: value, onChanged: (_) {}),
      ),
    ),
  );
}

/// A to-do row: tap anywhere to tick it off.
///
/// Use for: preparation steps and short task lists. Don't use for: consent
/// or multi-select in a form (use [ContrastCheckbox]).
///
/// States: to do, done (the title turns quiet; it is not struck through),
/// focused, pressed, disabled.
///
/// Tokens: [ContrastColors.surface], [ContrastRadius.container],
/// [ContrastTypography.bodyLarge], [ContrastTypography.bodyMedium].
class ContrastChecklistItem extends StatelessWidget {
  /// A to-do reading [title].
  const ContrastChecklistItem({
    super.key,
    required this.title,
    required this.done,
    required this.onChanged,
    this.subtitle,
  });

  /// What to do.
  final String title;

  /// Whether it is done.
  final bool done;

  /// Called with the new value. Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// The supporting line.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final change = onChanged;
    return Semantics(
      container: true,
      checked: done,
      enabled: change != null,
      child: ContrastFocusHost(
        shape: ContrastShape.container,
        builder: (context, node) => Material(
          color: c.surface,
          shape: ContrastShape.container,
          clipBehavior: Clip.antiAlias,
          // contrast-ignore: raw-gesture — Semantics(checked:) is above.
          child: InkWell(
            focusNode: node,
            onTap: change == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    change(!done);
                  },
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ContrastSpace.lg,
                ContrastSpace.sm,
                ContrastSpace.sm,
                ContrastSpace.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: ContrastMotion.of(
                            context,
                            ContrastMotion.fast,
                          ),
                          style: t.bodyLarge.copyWith(
                            color: done ? c.textSecondary : c.textPrimary,
                          ),
                          child: Text(title),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: t.bodyMedium.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _CheckMark(value: done),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
