// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'inputs.dart';

/// A column in a [ContrastTable].
@immutable
class ContrastColumn {
  /// A column titled [label]. [numeric] columns align to the end and use
  /// tabular figures.
  const ContrastColumn(this.label, {this.numeric = false, this.tooltip});

  /// The header label.
  final String label;

  /// Whether the column holds numbers.
  final bool numeric;

  /// Optional explanation of the header.
  final String? tooltip;
}

/// A row in a [ContrastTable].
@immutable
class ContrastDataRow {
  /// A row of [cells], one per column.
  const ContrastDataRow({
    required this.cells,
    this.selected = false,
    this.onSelectChanged,
  });

  /// The cell texts.
  final List<String> cells;

  /// Whether the row is selected (checkbox checked, muted fill).
  final bool selected;

  /// Makes the row selectable with a checkbox.
  final ValueChanged<bool?>? onSelectChanged;
}

/// A data table with a sunken header, hairline rows and optional
/// selection. Scrolls horizontally when wider than the screen.
///
/// Use for: comparing structured records across several attributes
/// (orders, transactions, specs). Don't use for: simple lists on phones
/// (use [ContrastListTile]) or layouts.
///
/// States: idle, row hovered/pressed, row selected (checkbox + muted
/// fill), sorted column (arrow + bold header).
///
/// Tokens: [ContrastColors.surfaceSunken] (header),
/// [ContrastTypography.labelSmall] (header), [ContrastTypography.bodyMedium]
/// (cells), [ContrastSize.controlMd] rows.
class ContrastTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const ContrastTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
  });

  /// The columns.
  final List<ContrastColumn> columns;

  /// The rows; each has one cell per column.
  final List<ContrastDataRow> rows;

  /// The sorted column, if any.
  final int? sortColumnIndex;

  /// The sort direction.
  final bool sortAscending;

  /// Called when a header is tapped to sort.
  final void Function(int column, bool ascending)? onSort;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderSubtle),
        borderRadius: ContrastRadius.menuAll,
      ),
      child: ClipRRect(
        borderRadius: ContrastRadius.menuAll,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            sortColumnIndex: sortColumnIndex,
            sortAscending: sortAscending,
            showCheckboxColumn: rows.any((r) => r.onSelectChanged != null),
            columns: [
              for (var i = 0; i < columns.length; i++)
                DataColumn(
                  label: Text(
                    columns[i].label.toUpperCase(),
                    style: i == sortColumnIndex
                        ? context.type.labelSmall.copyWith(
                            color: c.textPrimary,
                            fontWeight: ContrastWeight.bold,
                          )
                        : null,
                  ),
                  numeric: columns[i].numeric,
                  tooltip: columns[i].tooltip,
                  onSort: onSort,
                ),
            ],
            rows: [
              for (final r in rows)
                DataRow(
                  selected: r.selected,
                  onSelectChanged: r.onSelectChanged,
                  cells: [
                    for (var i = 0; i < r.cells.length; i++)
                      DataCell(
                        Text(
                          r.cells[i],
                          style: columns[i].numeric
                              ? context.type.bodyMedium.tabular
                              : null,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Date selection: [ContrastDatePicker.show] opens the themed Material
/// calendar; [ContrastDateField] is a read-only field that opens it.
abstract final class ContrastDatePicker {
  /// Opens the date picker; resolves with the chosen date or null.
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initial,
    required DateTime first,
    required DateTime last,
    String? helpText,
  }) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    helpText: helpText,
  );
}

/// A labelled date field that opens [ContrastDatePicker] when tapped.
///
/// Use for: dates where the calendar helps (bookings, deadlines). Don't use
/// for: dates of birth or dates far away (use a text field with format
/// hint, e.g. "DD / MM / YYYY").
///
/// States: empty (hint), filled (formatted in the app's locale), error,
/// disabled.
///
/// Tokens: inherits [ContrastTextField]; [ContrastIcons.calendar].
class ContrastDateField extends StatelessWidget {
  /// A date field reading [label].
  const ContrastDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.hint = 'Select a date',
    this.helper,
    this.error,
    this.optional = false,
  });

  /// The visible label.
  final String label;

  /// The chosen date, or null.
  final DateTime? value;

  /// Called with the chosen date. Null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// The earliest allowed date.
  final DateTime first;

  /// The latest allowed date.
  final DateTime last;

  /// Shown when empty.
  final String hint;

  /// Guidance under the field.
  final String? helper;

  /// An error message.
  final String? error;

  /// Marks the field "(optional)".
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final change = onChanged;
    return ContrastTextField(
      key: ValueKey(v),
      label: label,
      initialValue: v == null ? null : ContrastFormat.date(context, v),
      hint: hint,
      helper: helper,
      error: error,
      optional: optional,
      readOnly: true,
      enabled: change != null,
      prefixIcon: ContrastIcons.calendar,
      onTap: change == null
          ? null
          : () async {
              final now = DateTime.now();
              final init =
                  v ??
                  (now.isBefore(first)
                      ? first
                      : now.isAfter(last)
                      ? last
                      : now);
              final picked = await ContrastDatePicker.show(
                context,
                initial: init,
                first: first,
                last: last,
                helpText: label,
              );
              if (picked != null) change(picked);
            },
    );
  }
}
