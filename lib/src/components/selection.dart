// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';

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
/// States: unchecked (2dp [ContrastColors.borderStrong] box), checked
/// (solid [ContrastColors.selected] box, check mark), indeterminate (dash,
/// with [tristate]), disabled, focused, and [error] (2dp border + message).
///
/// Tokens: [ContrastSize.selectionBox], [ContrastRadius.sm],
/// [ContrastStroke.strong], [ContrastColors.selected].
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

  /// Optional supporting text (radio groups only).
  final String? description;

  /// Optional icon (segmented controls only).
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
  });

  /// The visible label: the setting's name, not "Enable X".
  final String label;

  /// On or off.
  final bool value;

  /// Called with the new value. Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// Optional supporting text.
  final String? description;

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
/// Don't use for: primary actions (use [ContrastButton]) or static labels
/// (use [ContrastTag]).
///
/// States: unselected (hairline outline), selected (solid
/// [ContrastColors.selected] fill, white label, check mark), disabled,
/// focused, pressed.
///
/// Anatomy: a pill ([ContrastShape.pill]) with an optional icon and the
/// label; input chips end in a remove button.
///
/// Tokens: [ContrastRadius.control], [ContrastColors.selected],
/// [ContrastTypography.labelMedium], [ContrastSize.minTouch] (hit area).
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
  });

  /// The visible label.
  final String label;

  /// The behaviour.
  final ContrastChipKind kind;

  /// Whether the chip is on.
  final bool selected;

  /// Called with the new state (filter/choice). Null disables the chip.
  final ValueChanged<bool>? onSelected;

  /// Called when the remove button is pressed (input chips).
  final VoidCallback? onDeleted;

  /// An optional leading icon (unselected state).
  final ContrastIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.type.labelMedium.copyWith(
      color: selected ? c.onSelected : c.textPrimary,
    );
    final avatar = icon == null || selected
        ? null
        : ContrastIcon(icon!, size: ContrastSize.iconSm, color: c.textPrimary);
    return switch (kind) {
      ContrastChipKind.filter => FilterChip(
        label: Text(label),
        labelStyle: style,
        selected: selected,
        onSelected: onSelected,
        avatar: avatar,
      ),
      ContrastChipKind.choice => ChoiceChip(
        label: Text(label),
        labelStyle: style,
        selected: selected,
        onSelected: onSelected,
        avatar: avatar,
      ),
      ContrastChipKind.input => InputChip(
        label: Text(label),
        labelStyle: style,
        selected: selected,
        onSelected: onSelected,
        onDeleted: onDeleted,
        deleteIcon: ContrastIcon(
          ContrastIcons.close,
          size: ContrastSize.iconXs,
          color: selected ? c.onSelected : c.textPrimary,
        ),
        deleteButtonTooltipMessage: 'Remove $label',
        avatar: avatar,
      ),
    };
  }
}

/// A pill track of 2–4 segments; exactly one is selected.
///
/// Use for: switching a view or mode in place (List / Map, Day / Week /
/// Month, Upcoming / Past). Don't use for: navigation between pages (use
/// [ContrastBottomNav]) or form answers (use [ContrastRadioGroup]).
///
/// Anatomy: a 48dp [ContrastColors.surface] pill track with a hairline rim
/// (it matches the white cards around it on the canvas and on sheets); the
/// selected segment is a solid [ContrastColors.selected] pill inset 4dp,
/// which slides to the chosen segment (instant under reduce motion).
/// States: unselected ([ContrastColors.textPrimary], medium), selected
/// (bold [ContrastColors.onSelected] label on the pill), disabled, focused
/// (ring following the track), pressed (pill ink). Each segment's hit area
/// spans the full 48dp height. Labels stay on one line and ellipsize.
///
/// Tokens: [ContrastColors.selected], [ContrastColors.surface],
/// [ContrastColors.borderSubtle], [ContrastRadius.control],
/// [ContrastTypography.labelLarge], [ContrastSize.minTouch],
/// [ContrastMotion.normal].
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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final change = onChanged;
    final n = segments.length;
    final index = segments.indexWhere((s) => s.value == selected);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final step = n == 1 ? 0.0 : 2 / (n - 1);
    final x = -1 + step * (index < 0 ? 0 : index);
    const inset = ContrastSpace.xs + ContrastStroke.hairline;
    final control = Container(
      height: ContrastSize.minTouch,
      decoration: ShapeDecoration(color: c.surface, shape: ContrastShape.pill),
      // The rim is drawn over the track so every segment's hit area spans
      // the full height; only the pill is inset.
      foregroundDecoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: c.borderSubtle)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (index >= 0)
            Padding(
              padding: const EdgeInsets.all(inset),
              child: AnimatedAlign(
                duration: ContrastMotion.of(context, ContrastMotion.normal),
                curve: ContrastMotion.standard,
                alignment: Alignment(rtl ? -x : x, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: change == null ? c.actionDisabled : c.selected,
                      shape: ContrastShape.pill,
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
        ? c.onSelected
        : c.textPrimary;
    return Semantics(
      button: true,
      selected: on,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      label: s.label,
      excludeSemantics: true,
      onTap: enabled ? () => change(s.value) : null,
      child: InkWell(
        customBorder: ContrastShape.pill,
        overlayColor: ContrastTheme.stateLayer(
          on ? c.onSelected : c.textPrimary,
        ),
        onTap: enabled
            ? () {
                if (!on) change(s.value);
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (s.icon != null) ...[
                ContrastIcon(s.icon!, size: ContrastSize.iconSm, color: fg),
                ContrastSpace.gapXs,
              ],
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: ContrastMotion.of(context, ContrastMotion.fast),
                  style: context.type.labelLarge.copyWith(
                    color: fg,
                    fontWeight: on
                        ? ContrastWeight.bold
                        : ContrastWeight.medium,
                  ),
                  child: Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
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
/// Anatomy: one 48dp pill with a hairline rim holding minus, the value and
/// plus (circular icon buttons). States: idle, at [min] (minus disabled),
/// at [max] (plus disabled), disabled. Screen readers get an adjustable
/// value with increase and decrease actions.
///
/// Tokens: [ContrastSize.minTouch], [ContrastRadius.control],
/// [ContrastTypography.titleMedium] (tabular figures),
/// [ContrastColors.borderStrong].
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
  });

  /// The current value.
  final int value;

  /// Called with the new value. Null disables the stepper.
  final ValueChanged<int>? onChanged;

  /// What is being counted ("Quantity", "Adults").
  final String semanticLabel;

  /// The lowest value.
  final int min;

  /// The highest value.
  final int max;

  /// The increment.
  final int step;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final canDec = change != null && value - step >= min;
    final canInc = change != null && value + step <= max;
    return Semantics(
      label: semanticLabel,
      value: ContrastFormat.number(value),
      increasedValue: canInc ? ContrastFormat.number(value + step) : null,
      decreasedValue: canDec ? ContrastFormat.number(value - step) : null,
      onIncrease: canInc ? () => change(value + step) : null,
      onDecrease: canDec ? () => change(value - step) : null,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colors.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: change == null
                  ? context.colors.borderDisabled
                  : context.colors.borderStrong,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContrastIconButton(
              icon: ContrastIcons.remove,
              semanticLabel: 'Decrease $semanticLabel',
              onPressed: canDec ? () => change(value - step) : null,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: ContrastSize.minTouch,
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
              onPressed: canInc ? () => change(value + step) : null,
            ),
          ],
        ),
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
