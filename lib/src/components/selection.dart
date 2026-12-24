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
                Icon(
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
  final IconData? icon;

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
/// States: off (outlined track, grey thumb), on (solid
/// [ContrastColors.selected] track, thumb with a check mark — on is never
/// shown by fill alone), disabled, focused.
///
/// Tokens: [ContrastColors.selected], [ContrastStroke.strong],
/// [ContrastSize.minTouch].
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
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: _subtitle(context, description),
  );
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
/// Tokens: [ContrastRadius.md], [ContrastColors.selected],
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
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.type.labelMedium.copyWith(
      color: selected ? c.onSelected : c.textPrimary,
    );
    final avatar = icon == null || selected
        ? null
        : Icon(icon, size: ContrastSize.iconSm, color: c.textPrimary);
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
        deleteIcon: const Icon(ContrastIcons.close, size: ContrastSize.iconXs),
        deleteButtonTooltipMessage: 'Remove $label',
        avatar: avatar,
      ),
    };
  }
}

/// A row of 2–4 connected segments; exactly one is selected.
///
/// Use for: switching a view or mode in place (List / Map, Day / Week /
/// Month). Don't use for: navigation between pages (use [ContrastTabBar]
/// or [ContrastBottomNav]) or form answers (use [ContrastRadioGroup]).
///
/// States: unselected (outline), selected (solid [ContrastColors.selected],
/// bold label), disabled, focused.
///
/// Tokens: [ContrastColors.selected], [ContrastRadius.md],
/// [ContrastTypography.labelMedium].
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

  /// Whether to fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final control = SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final s in segments)
          ButtonSegment<T>(
            value: s.value,
            enabled: s.enabled,
            icon: s.icon == null ? null : Icon(s.icon),
            label: Text(
              s.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: s.value == selected
                  ? const TextStyle(fontWeight: ContrastWeight.bold)
                  : null,
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: onChanged == null
          ? null
          : (set) => onChanged!(set.first),
    );
    return expand ? SizedBox(width: double.infinity, child: control) : control;
  }
}

/// A quantity stepper: minus, the value, plus.
///
/// Use for: small integer quantities (items in a basket, guests, seats).
/// Don't use for: large or precise numbers (use a numeric
/// [ContrastTextField]) or continuous values (use [ContrastSlider]).
///
/// States: idle, at [min] (minus disabled), at [max] (plus disabled),
/// disabled. Screen readers get an adjustable value with increase and
/// decrease actions.
///
/// Tokens: [ContrastSize.minTouch], [ContrastTypography.titleMedium]
/// (tabular figures), [ContrastColors.borderStrong].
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ContrastIconButton(
            icon: ContrastIcons.remove,
            semanticLabel: 'Decrease $semanticLabel',
            variant: ContrastIconButtonVariant.outlined,
            onPressed: canDec ? () => change(value - step) : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: ContrastSize.minTouch),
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
            onPressed: canInc ? () => change(value + step) : null,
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
/// Anatomy: [label] and the formatted current value above the track.
/// States: idle, dragging (value bubble), disabled, focused (arrow keys).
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
