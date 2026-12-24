import 'package:flutter/material.dart';

import '../tokens/tokens.dart';

/// The Contrast theme: semantic colour roles and a type scale, carried as a
/// [ThemeExtension] and expanded into a complete Material 3 [ThemeData] by
/// [material].
///
/// ```dart
/// MaterialApp(
///   theme: ContrastTheme.material(ContrastTheme.light),
///   darkTheme: ContrastTheme.material(ContrastTheme.dark),
/// );
/// ```
///
/// Every Material widget in the app then looks like Contrast, and every
/// Contrast component reads its roles with `context.colors` and
/// `context.type`.
///
/// To theme a product, change roles or the type scale, not components:
/// `ContrastTheme.light.copyWith(typography: ContrastTypography.withFamily(
/// 'Inter'))`. See GUIDELINES.md, "Theming & extending".
@immutable
class ContrastTheme extends ThemeExtension<ContrastTheme> {
  /// A theme from colour roles and a type scale.
  const ContrastTheme({required this.colors, required this.typography});

  /// The semantic colour roles every component reads.
  final ContrastColors colors;

  /// The type scale every component reads.
  final ContrastTypography typography;

  /// White canvas, black ink, system font.
  static final ContrastTheme light = ContrastTheme(
    colors: ContrastColors.light,
    typography: ContrastTypography.standard,
  );

  /// Black canvas, white ink, system font.
  static final ContrastTheme dark = ContrastTheme(
    colors: ContrastColors.dark,
    typography: ContrastTypography.standard,
  );

  /// The nearest Contrast theme, or [light] outside a Contrast app.
  static ContrastTheme of(BuildContext context) =>
      Theme.of(context).extension<ContrastTheme>() ?? light;

  @override
  ContrastTheme copyWith({
    ContrastColors? colors,
    ContrastTypography? typography,
  }) => ContrastTheme(
    colors: colors ?? this.colors,
    typography: typography ?? this.typography,
  );

  @override
  ContrastTheme lerp(covariant ContrastTheme? other, double t) =>
      t < 0.5 ? this : (other ?? this);

  /// Ink state layers over a surface: hover 6%, focus 10%, pressed 12%,
  /// dragged 16% of [ink]. No hue is ever introduced by a state.
  static WidgetStateProperty<Color?> stateLayer(Color ink) =>
      WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.dragged)) {
          return ink.withValues(alpha: ContrastOpacity.dragged);
        }
        if (s.contains(WidgetState.pressed)) {
          return ink.withValues(alpha: ContrastOpacity.pressed);
        }
        if (s.contains(WidgetState.focused)) {
          return ink.withValues(alpha: ContrastOpacity.focus);
        }
        if (s.contains(WidgetState.hovered)) {
          return ink.withValues(alpha: ContrastOpacity.hover);
        }
        return null;
      });

  /// A complete Material 3 [ThemeData] built from [theme] (defaults to
  /// [light]). Pass [ContrastTheme.dark] for the dark variant, or any
  /// `copyWith` of either.
  static ThemeData material([ContrastTheme? theme]) {
    final th = theme ?? light;
    final c = th.colors;
    final t = th.typography;

    final scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.action,
      onPrimary: c.onAction,
      primaryContainer: c.surfaceMuted,
      onPrimaryContainer: c.textPrimary,
      secondary: c.textPrimary,
      onSecondary: c.canvas,
      secondaryContainer: c.surfaceMuted,
      onSecondaryContainer: c.textPrimary,
      tertiary: c.textPrimary,
      onTertiary: c.canvas,
      tertiaryContainer: c.surfaceMuted,
      onTertiaryContainer: c.textPrimary,
      error: c.status,
      onError: c.canvas,
      errorContainer: c.surfaceMuted,
      onErrorContainer: c.textPrimary,
      surface: c.canvas,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceDim: c.surfaceMuted,
      surfaceBright: c.surface,
      surfaceContainerLowest: c.canvas,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.borderStrong,
      outlineVariant: c.borderSubtle,
      shadow: c.shadow,
      scrim: c.scrim,
      inverseSurface: c.surfaceInverse,
      onInverseSurface: c.onSurfaceInverse,
      inversePrimary: c.onAction,
      surfaceTint: Colors.transparent,
    );

    final textTheme = TextTheme(
      displayLarge: t.displayLarge,
      displayMedium: t.displayMedium,
      displaySmall: t.displaySmall,
      headlineLarge: t.headlineLarge,
      headlineMedium: t.headlineMedium,
      headlineSmall: t.headlineSmall,
      titleLarge: t.titleLarge,
      titleMedium: t.titleMedium,
      titleSmall: t.titleSmall,
      bodyLarge: t.bodyLarge,
      bodyMedium: t.bodyMedium,
      bodySmall: t.bodySmall,
      labelLarge: t.labelLarge,
      labelMedium: t.labelMedium,
      labelSmall: t.labelSmall,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    // Every single-line control is a pill; containers keep finite radii.
    const controlShape = ContrastShape.pill;
    const buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: ContrastSpace.xl,
    );
    const buttonMin = Size(ContrastSize.minTouch, ContrastSize.controlMd);

    WidgetStateProperty<Color> fg(Color enabled) =>
        WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? c.textDisabled : enabled,
        );

    final floatingSide = ContrastElevation.floatingBorder(c);

    OutlineInputBorder field(BorderSide side) => OutlineInputBorder(
      borderRadius: ContrastRadius.fieldAll,
      borderSide: side,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      cardColor: c.surface,
      dividerColor: c.borderSubtle,
      disabledColor: c.textDisabled,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      fontFamily: t.bodyLarge.fontFamily,
      fontFamilyFallback: t.bodyLarge.fontFamilyFallback,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      hoverColor: c.textPrimary.withValues(alpha: ContrastOpacity.hover),
      focusColor: c.textPrimary.withValues(alpha: ContrastOpacity.focus),
      highlightColor: Colors.transparent,
      splashColor: c.textPrimary.withValues(alpha: ContrastOpacity.pressed),
      iconTheme: IconThemeData(color: c.textPrimary, size: ContrastSize.iconMd),
      primaryIconTheme: IconThemeData(
        color: c.onAction,
        size: ContrastSize.iconMd,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.textPrimary,
        selectionColor: c.textPrimary.withValues(
          alpha: ContrastOpacity.dragged,
        ),
        selectionHandleColor: c.textPrimary,
      ),
      extensions: [th],

      // ── Buttons ────────────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMin),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          elevation: const WidgetStatePropertyAll(ContrastElevation.flat),
          iconSize: const WidgetStatePropertyAll(ContrastSize.iconSm),
          textStyle: WidgetStatePropertyAll(t.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.disabled) ? c.actionDisabled : c.action,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? c.onActionDisabled
                : c.onAction,
          ),
          overlayColor: stateLayer(c.onAction),
          animationDuration: ContrastMotion.fast,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMin),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          elevation: const WidgetStatePropertyAll(ContrastElevation.flat),
          textStyle: WidgetStatePropertyAll(t.labelLarge),
          backgroundColor: WidgetStatePropertyAll(c.surfaceMuted),
          foregroundColor: fg(c.textPrimary),
          overlayColor: stateLayer(c.textPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMin),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          iconSize: const WidgetStatePropertyAll(ContrastSize.iconSm),
          textStyle: WidgetStatePropertyAll(t.labelLarge),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: fg(c.textPrimary),
          side: WidgetStateProperty.resolveWith(
            (s) => BorderSide(
              color: s.contains(WidgetState.disabled)
                  ? c.borderDisabled
                  : c.textPrimary,
            ),
          ),
          overlayColor: stateLayer(c.textPrimary),
          animationDuration: ContrastMotion.fast,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMin),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: ContrastSpace.md),
          ),
          shape: const WidgetStatePropertyAll(controlShape),
          iconSize: const WidgetStatePropertyAll(ContrastSize.iconSm),
          textStyle: WidgetStatePropertyAll(
            t.labelLarge.copyWith(decoration: TextDecoration.underline),
          ),
          foregroundColor: fg(c.textPrimary),
          overlayColor: stateLayer(c.textPrimary),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(ContrastSize.minTouchSize),
          iconSize: const WidgetStatePropertyAll(ContrastSize.iconMd),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          foregroundColor: fg(c.textPrimary),
          overlayColor: stateLayer(c.textPrimary),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.action,
        foregroundColor: c.onAction,
        elevation: ContrastElevation.floating,
        focusElevation: ContrastElevation.floating,
        hoverElevation: ContrastElevation.floating,
        highlightElevation: ContrastElevation.floating,
        shape: controlShape,
      ),

      // ── Inputs ─────────────────────────────────────────────────────────
      // Filled fields: a neutral fill with no stroke at rest, a 2dp ink
      // ring on focus, a 1dp strong stroke (plus icon and words) on error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceMuted,
        isDense: false,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.lg,
          vertical: ContrastSpace.lg,
        ),
        constraints: const BoxConstraints(minHeight: ContrastSize.controlLg),
        labelStyle: t.bodyLarge.copyWith(color: c.textSecondary),
        floatingLabelStyle: t.bodyLarge.copyWith(color: c.textPrimary),
        hintStyle: t.bodyLarge.copyWith(color: c.textSecondary),
        helperStyle: t.bodySmall.copyWith(color: c.textSecondary),
        errorStyle: t.bodySmall.emphasized.copyWith(color: c.status),
        helperMaxLines: 3,
        errorMaxLines: 3,
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        border: field(BorderSide.none),
        enabledBorder: field(BorderSide.none),
        focusedBorder: field(
          BorderSide(color: c.borderSelected, width: ContrastStroke.strong),
        ),
        errorBorder: field(BorderSide(color: c.status)),
        focusedErrorBorder: field(
          BorderSide(color: c.status, width: ContrastStroke.strong),
        ),
        disabledBorder: field(BorderSide.none),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStatePropertyAll(c.surfaceMuted),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(ContrastElevation.flat),
        shape: const WidgetStatePropertyAll(controlShape),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(
                  color: c.borderSelected,
                  width: ContrastStroke.strong,
                )
              : BorderSide.none,
        ),
        overlayColor: stateLayer(c.textPrimary),
        constraints: const BoxConstraints(minHeight: ContrastSize.controlLg),
        textStyle: WidgetStatePropertyAll(
          t.bodyLarge.copyWith(color: c.textPrimary),
        ),
        hintStyle: WidgetStatePropertyAll(
          t.bodyLarge.copyWith(color: c.textSecondary),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(horizontal: ContrastSpace.lg),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: ContrastShape.small,
        side: WidgetStateBorderSide.resolveWith(
          (s) => BorderSide(
            width: ContrastStroke.strong,
            color: s.contains(WidgetState.disabled)
                ? c.borderDisabled
                : s.contains(WidgetState.selected)
                ? c.selected
                : c.borderStrong,
          ),
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => !s.contains(WidgetState.selected)
              ? Colors.transparent
              : s.contains(WidgetState.disabled)
              ? c.actionDisabled
              : c.selected,
        ),
        checkColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.onActionDisabled
              : c.onSelected,
        ),
        overlayColor: stateLayer(c.textPrimary),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.borderDisabled
              : s.contains(WidgetState.selected)
              ? c.selected
              : c.borderStrong,
        ),
        overlayColor: stateLayer(c.textPrimary),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.textDisabled
              : s.contains(WidgetState.selected)
              ? c.onSelected
              : c.borderStrong,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.actionDisabled
              : s.contains(WidgetState.selected)
              ? c.selected
              : c.surface,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.borderDisabled
              : s.contains(WidgetState.selected)
              ? c.selected
              : c.borderStrong,
        ),
        trackOutlineWidth: const WidgetStatePropertyAll(ContrastStroke.strong),
        // Material's thumbIcon only accepts font glyphs, so ContrastSwitch
        // draws its own pill track with a Hugeicons check in the thumb. This
        // theme covers raw Material switches used outside the kit.
        overlayColor: stateLayer(c.textPrimary),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.selected,
        disabledColor: c.actionDisabled,
        checkmarkColor: c.onSelected,
        deleteIconColor: c.textPrimary,
        labelStyle: t.labelMedium.copyWith(color: c.textPrimary),
        secondaryLabelStyle: t.labelMedium.copyWith(color: c.onSelected),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.sm,
        ),
        shape: controlShape,
        side: WidgetStateBorderSide.resolveWith(
          (s) => BorderSide(
            color: s.contains(WidgetState.disabled)
                ? c.borderDisabled
                : s.contains(WidgetState.selected)
                ? c.selected
                : c.borderStrong,
          ),
        ),
        color: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.actionDisabled
              : s.contains(WidgetState.selected)
              ? c.selected
              : c.surface,
        ),
        iconTheme: IconThemeData(
          color: c.textPrimary,
          size: ContrastSize.iconSm,
        ),
        showCheckmark: true,
        elevation: ContrastElevation.flat,
        pressElevation: ContrastElevation.flat,
      ),
      // Raw SegmentedButton: pill ends. ContrastSegmentedControl draws its
      // own pill track with a sliding solid pill instead.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMin),
          shape: const WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(t.labelMedium),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderStrong)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.selected : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? c.textDisabled
                : s.contains(WidgetState.selected)
                ? c.onSelected
                : c.textPrimary,
          ),
          overlayColor: stateLayer(c.textPrimary),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.selected,
        inactiveTrackColor: c.borderSubtle,
        thumbColor: c.selected,
        overlayColor: c.textPrimary.withValues(alpha: ContrastOpacity.pressed),
        valueIndicatorColor: c.surfaceInverse,
        valueIndicatorTextStyle: t.labelMedium.copyWith(
          color: c.onSurfaceInverse,
        ),
        disabledActiveTrackColor: c.borderDisabled,
        disabledInactiveTrackColor: c.borderSubtle,
        disabledThumbColor: c.borderDisabled,
        // Discrete steps snap without drawing a dot per step: a row of
        // dots reads as noise in a monotone UI. The value label carries it.
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        trackHeight: ContrastSize.progressTrack,
        // Pill language: a round thumb on a fully rounded track, the
        // value read out in a pill bubble.
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: const RoundSliderThumbShape(
          elevation: ContrastElevation.flat,
          pressedElevation: ContrastElevation.flat,
        ),
        valueIndicatorShape: const RoundedRectSliderValueIndicatorShape(),
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.floating,
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.dialogAll,
          side: floatingSide,
        ),
        headerBackgroundColor: c.surface,
        headerForegroundColor: c.textPrimary,
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.textDisabled
              : s.contains(WidgetState.selected)
              ? c.onSelected
              : c.textPrimary,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.selected : null,
        ),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? c.onSelected : c.textPrimary,
        ),
        todayBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.selected : null,
        ),
        todayBorder: BorderSide(
          color: c.borderSelected,
          width: ContrastStroke.strong,
        ),
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? c.onSelected : c.textPrimary,
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.selected : null,
        ),
        rangeSelectionBackgroundColor: c.surfaceMuted,
        dividerColor: c.borderSubtle,
        cancelButtonStyle: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
        ),
        confirmButtonStyle: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface,
        elevation: ContrastElevation.floating,
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.dialogAll,
          side: floatingSide,
        ),
      ),

      // ── Containers ─────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: ContrastElevation.flat,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.cardAll,
          side: BorderSide(color: c.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textPrimary,
        textColor: c.textPrimary,
        titleTextStyle: t.bodyLarge.copyWith(
          color: c.textPrimary,
          fontWeight: ContrastWeight.medium,
        ),
        subtitleTextStyle: t.bodyMedium.copyWith(color: c.textSecondary),
        leadingAndTrailingTextStyle: t.bodyMedium.copyWith(
          color: c.textSecondary,
        ),
        selectedColor: c.textPrimary,
        selectedTileColor: c.surfaceMuted,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.lg,
        ),
        minTileHeight: ContrastSize.controlMd,
        minVerticalPadding: ContrastSpace.sm,
        horizontalTitleGap: ContrastSpace.md,
      ),
      dividerTheme: DividerThemeData(
        color: c.borderSubtle,
        thickness: ContrastStroke.hairline,
        space: ContrastStroke.hairline,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: c.textPrimary,
        collapsedIconColor: c.textPrimary,
        textColor: c.textPrimary,
        collapsedTextColor: c.textPrimary,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: c.selected,
        textColor: c.onSelected,
        textStyle: t.labelSmall,
        smallSize: ContrastSize.badgeDot,
        largeSize: ContrastSize.badge,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.xs,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: t.labelSmall.copyWith(color: c.textSecondary),
        dataTextStyle: t.bodyMedium.copyWith(color: c.textPrimary),
        headingRowColor: WidgetStatePropertyAll(c.surfaceSunken),
        dividerThickness: ContrastStroke.hairline,
        dataRowMinHeight: ContrastSize.controlMd,
        dataRowMaxHeight: ContrastSize.controlLg,
        headingRowHeight: ContrastSize.controlMd,
        horizontalMargin: ContrastSpace.lg,
        columnSpacing: ContrastSpace.xl,
        dataRowColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.surfaceMuted : null,
        ),
      ),

      // ── Feedback & overlays ────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceInverse,
        contentTextStyle: t.bodyMedium.copyWith(color: c.onSurfaceInverse),
        actionTextColor: c.onSurfaceInverse,
        closeIconColor: c.onSurfaceInverse,
        behavior: SnackBarBehavior.floating,
        elevation: ContrastElevation.floating,
        insetPadding: const EdgeInsets.all(ContrastSpace.lg),
        shape: ContrastShape.toast,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.floating,
        shadowColor: c.shadow,
        barrierColor: c.scrim,
        insetPadding: const EdgeInsets.all(ContrastSpace.xl),
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.dialogAll,
          side: floatingSide,
        ),
        titleTextStyle: t.headlineSmall.copyWith(color: c.textPrimary),
        contentTextStyle: t.bodyLarge.copyWith(color: c.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.floating,
        modalElevation: ContrastElevation.floating,
        modalBarrierColor: c.scrim,
        shadowColor: c.shadow,
        showDragHandle: true,
        dragHandleColor: c.borderStrong,
        dragHandleSize: const Size(ContrastSpace.xxl, ContrastSpace.xs),
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.sheet,
          side: floatingSide,
        ),
        clipBehavior: Clip.antiAlias,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.textPrimary,
        linearTrackColor: c.borderSubtle,
        circularTrackColor: Colors.transparent,
        linearMinHeight: ContrastSize.progressTrack,
        borderRadius: ContrastRadius.fullAll,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.surfaceInverse,
          borderRadius: ContrastRadius.tooltipAll,
        ),
        textStyle: t.bodySmall.copyWith(color: c.onSurfaceInverse),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.md,
          vertical: ContrastSpace.sm,
        ),
        waitDuration: ContrastMotion.slow,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(ContrastElevation.floating),
          shadowColor: WidgetStatePropertyAll(c.shadow),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: ContrastRadius.menuAll,
              side: floatingSide,
            ),
          ),
          // Items are pills inset from the menu edge, so the press and focus
          // highlight is a pill, not a full-bleed band.
          padding: const WidgetStatePropertyAll(
            EdgeInsets.all(ContrastSpace.xs),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(ContrastSize.minTouch * 3, ContrastSize.minTouch),
          ),
          textStyle: WidgetStatePropertyAll(t.bodyLarge),
          foregroundColor: fg(c.textPrimary),
          iconColor: fg(c.textPrimary),
          overlayColor: stateLayer(c.textPrimary),
          shape: const WidgetStatePropertyAll(controlShape),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: ContrastSpace.md),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.floating,
        shadowColor: c.shadow,
        textStyle: t.bodyLarge.copyWith(color: c.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: ContrastRadius.menuAll,
          side: floatingSide,
        ),
      ),

      // ── Navigation ─────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.flat,
        scrolledUnderElevation: ContrastElevation.flat,
        centerTitle: false,
        toolbarHeight: ContrastSize.topBar,
        titleTextStyle: t.titleLarge.copyWith(color: c.textPrimary),
        iconTheme: IconThemeData(color: c.textPrimary),
        actionsIconTheme: IconThemeData(color: c.textPrimary),
      ),
      // Tabs: a solid pill slides behind the selected label; no underline,
      // no divider, no track.
      tabBarTheme: TabBarThemeData(
        labelColor: c.onSelected,
        unselectedLabelColor: c.textSecondary,
        labelStyle: t.labelLarge.copyWith(fontWeight: ContrastWeight.bold),
        unselectedLabelStyle: t.labelLarge.copyWith(
          fontWeight: ContrastWeight.medium,
        ),
        indicatorColor: c.selected,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: ShapeDecoration(color: c.selected, shape: controlShape),
        labelPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.lg,
        ),
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        overlayColor: stateLayer(c.textPrimary),
        splashBorderRadius: ContrastRadius.controlAll,
        tabAlignment: TabAlignment.start,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.flat,
        height: ContrastSize.bottomNav,
        indicatorColor: c.selected,
        indicatorShape: controlShape,
        overlayColor: stateLayer(c.textPrimary),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: ContrastSize.iconMd,
            color: s.contains(WidgetState.selected)
                ? c.onSelected
                : c.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? t.labelMedium.copyWith(
                  color: c.textPrimary,
                  fontWeight: ContrastWeight.bold,
                )
              : t.labelMedium.copyWith(
                  color: c.textSecondary,
                  fontWeight: ContrastWeight.medium,
                ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.canvas,
        elevation: ContrastElevation.flat,
        minWidth: ContrastSize.rail,
        indicatorColor: c.selected,
        indicatorShape: controlShape,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(
          color: c.onSelected,
          size: ContrastSize.iconMd,
        ),
        unselectedIconTheme: IconThemeData(
          color: c.textSecondary,
          size: ContrastSize.iconMd,
        ),
        selectedLabelTextStyle: t.labelMedium.copyWith(
          color: c.textPrimary,
          fontWeight: ContrastWeight.bold,
        ),
        unselectedLabelTextStyle: t.labelMedium.copyWith(
          color: c.textSecondary,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: ContrastElevation.floating,
        scrimColor: c.scrim,
        shape: const RoundedRectangleBorder(),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.borderStrong),
        radius: const Radius.circular(ContrastRadius.full),
      ),
    );
  }
}

/// Shorthands for reading the Contrast theme in widgets.
extension ContrastContext on BuildContext {
  /// The nearest [ContrastTheme].
  ContrastTheme get contrast => ContrastTheme.of(this);

  /// The nearest colour roles.
  ContrastColors get colors => ContrastTheme.of(this).colors;

  /// The nearest type scale.
  ContrastTypography get type => ContrastTheme.of(this).typography;

  /// Whether the ambient text direction is right-to-left.
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
