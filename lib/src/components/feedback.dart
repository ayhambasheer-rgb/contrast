// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';

/// An inline notice (banner) about the page or a section.
///
/// Use for: persistent messages tied to content — a form-level error, an
/// offline notice, a policy change, a success summary that should stay.
/// Don't use for: transient confirmation (use [ContrastToast]) or decisions
/// that block progress (use [ContrastDialog]).
///
/// Anatomy: status icon, optional bold [title], [message], optional action
/// and dismiss button. Status without colour: info and success draw a
/// hairline outline; warning a 2dp outline; error a 2dp outline plus a
/// solid 4dp leading bar and a bold title. Errors are announced politely
/// as a live region.
///
/// Tokens: [ContrastRadius.container], [ContrastStroke.hairline],
/// [ContrastStroke.strong], [ContrastStroke.bar], [ContrastSpace.lg].
class ContrastNotice extends StatelessWidget {
  /// A notice with a [status] and a [message].
  const ContrastNotice({
    super.key,
    required this.message,
    this.status = ContrastStatus.info,
    this.title,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  /// The message: what happened and what to do.
  final String message;

  /// The status.
  final ContrastStatus status;

  /// An optional short title.
  final String? title;

  /// An optional action label ("Retry").
  final String? actionLabel;

  /// Called when the action is pressed.
  final VoidCallback? onAction;

  /// Shows a close button when set.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final strong = status.isStrong;
    final isError = status == ContrastStatus.error;
    final body = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ContrastSpace.lg,
        ContrastSpace.md,
        ContrastSpace.xs,
        ContrastSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: ContrastSpace.xxs),
            child: ContrastIcon(
              status.icon,
              color: c.status,
              size: ContrastSize.iconMd,
            ),
          ),
          ContrastSpace.gapMd,
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: ContrastSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: isError
                          ? t.titleSmall.copyWith(
                              fontWeight: ContrastWeight.bold,
                            )
                          : t.titleSmall,
                    ),
                  Text(
                    message,
                    style: t.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                  if (actionLabel != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: ContrastSpace.xs,
                      ),
                      child: ContrastButton(
                        label: actionLabel!,
                        onPressed: onAction,
                        variant: ContrastButtonVariant.secondary,
                        size: ContrastButtonSize.small,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (onDismiss != null)
            ContrastIconButton(
              icon: ContrastIcons.close,
              semanticLabel: 'Dismiss',
              onPressed: onDismiss,
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      liveRegion: isError,
      label: status.label,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: ContrastRadius.containerAll,
          border: Border.all(
            color: strong ? c.borderSelected : c.borderStrong,
            width: strong ? ContrastStroke.strong : ContrastStroke.hairline,
          ),
        ),
        child: isError
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: ContrastStroke.bar,
                      child: ColoredBox(color: c.status),
                    ),
                    Expanded(child: body),
                  ],
                ),
              )
            : body,
      ),
    );
  }
}

/// Transient feedback at the bottom of the screen (a SnackBar).
///
/// Use for: confirming an action the user just took ("Saved", "Item
/// removed — Undo"). Don't use for: errors that need action (use
/// [ContrastNotice] or a field error) or anything the user must read
/// (toasts vanish).
///
/// Anatomy: inverse surface, status icon, one line of text, optional single
/// action (typically Undo). Shape: [ContrastRadius.toast] — exactly a pill
/// at one line, a rounded rectangle (not a blob) when the message wraps at
/// large text sizes. Duration 4s, 10s with an action; never for critical
/// information.
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastRadius.toast],
/// [ContrastElevation.floating].
abstract final class ContrastToast {
  /// Shows a toast reading [message].
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    String message, {
    ContrastStatus? status,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        duration:
            duration ??
            (actionLabel == null
                ? const Duration(seconds: 4)
                : const Duration(seconds: 10)),
        content: Semantics(
          liveRegion: true,
          label: status == null ? message : '${status.label}: $message',
          excludeSemantics: true,
          child: Row(
            children: [
              if (status != null) ...[
                ContrastIcon(
                  status.icon,
                  color: c.onSurfaceInverse,
                  size: ContrastSize.iconSm,
                ),
                ContrastSpace.gapMd,
              ],
              Expanded(child: Text(message)),
            ],
          ),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: c.onSurfaceInverse,
                onPressed: onAction ?? () {},
              ),
      ),
    );
  }
}

/// A modal dialog for a decision that must be made now.
///
/// Use for: confirming destructive or irreversible actions, and short
/// decisions that block the task. Don't use for: information that can sit
/// inline (use [ContrastNotice]), long forms (use a page or
/// [ContrastBottomSheet]), or success messages (use [ContrastToast]).
///
/// Anatomy: a 28dp-corner surface ([ContrastRadius.dialog]); [title] in
/// headline-small (a question or statement), [message] (the consequence),
/// actions at the end: a tertiary pill to dismiss and one confirm pill
/// whose label repeats the verb ("Delete", not "OK"). The confirm is the
/// primary pill — except for destructive actions, where it is the
/// destructive pill (secondary style, 2dp strong rim, warning icon), never
/// the filled primary.
///
/// Tokens: [ContrastRadius.dialog], [ContrastColors.surface],
/// [ContrastColors.scrim], [ContrastSize.maxDialogWidth].
class ContrastDialog extends StatelessWidget {
  /// A dialog with a title, message and actions.
  const ContrastDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.actions = const [],
    this.icon,
  });

  /// The title: a question or a short statement.
  final String title;

  /// The body text.
  final String? message;

  /// Optional extra content under the message.
  final Widget? content;

  /// The actions, dismiss first, confirm last.
  final List<Widget> actions;

  /// An optional icon above the title (e.g. [ContrastIcons.warning]).
  final ContrastIconData? icon;

  /// Asks the user to confirm; resolves true on confirm, false otherwise.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
  }) => _show(context, title, message, confirmLabel, cancelLabel, false);

  /// Asks the user to confirm an irreversible action. The confirm is the
  /// destructive pill (2dp rim, warning icon), not the filled primary.
  static Future<bool> destructive(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
  }) => _show(context, title, message, confirmLabel, cancelLabel, true);

  static Future<bool> _show(
    BuildContext context,
    String title,
    String message,
    String confirmLabel,
    String cancelLabel,
    bool destructive,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContrastDialog(
        title: title,
        message: message,
        actions: [
          ContrastButton(
            label: cancelLabel,
            variant: ContrastButtonVariant.tertiary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ContrastButton(
            label: confirmLabel,
            icon: destructive ? ContrastIcons.warning : null,
            variant: destructive
                ? ContrastButtonVariant.destructive
                : ContrastButtonVariant.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: ContrastSize.maxDialogWidth),
    child: AlertDialog(
      icon: icon == null
          ? null
          : ContrastIcon(
              icon!,
              size: ContrastSize.iconLg,
              color: context.colors.status,
            ),
      iconColor: context.colors.status,
      title: Text(title),
      scrollable: true,
      content: message == null && content == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message != null) Text(message!),
                if (content != null) ...[ContrastSpace.gapLg, content!],
              ],
            ),
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: ContrastSpace.sm,
      actionsAlignment: MainAxisAlignment.end,
      actionsPadding: const EdgeInsetsDirectional.fromSTEB(
        ContrastSpace.xl,
        0,
        ContrastSpace.xl,
        ContrastSpace.xl,
      ),
      actions: actions,
    ),
  );
}

/// A panel that slides up from the bottom for a focused sub-task.
///
/// Use for: short sub-tasks and choices in context (filters, sort, share,
/// pick an option, a short form). Don't use for: critical decisions (use
/// [ContrastDialog]) or long flows (use a page).
///
/// Anatomy: 28dp top corners ([ContrastRadius.sheet]), a pill drag handle,
/// a header with the title on the start side and a close button on the end
/// side, content that hugs its height up to [maxHeightFactor] of the screen
/// and scrolls inside beyond that, and optional sticky [actions] above a
/// hairline. Dismiss by drag, scrim tap, close, Escape or back. Respects
/// the keyboard inset and the bottom safe area.
///
/// Tokens: [ContrastRadius.sheet], [ContrastColors.surface] (or
/// [ContrastColors.canvas] with `canvas: true`), [ContrastColors.scrim],
/// [ContrastSpace.lg].
abstract final class ContrastBottomSheet {
  /// The share of the screen height a sheet grows to before it scrolls.
  static const double maxHeightFactor = 0.85;

  /// Shows a modal sheet; resolves with the value it is popped with.
  /// [canvas] draws the sheet in the grey canvas colour so white rows and
  /// cards read on it (fields inside flip to a white fill).
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    List<Widget> actions = const [],
    bool canvas = false,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: canvas ? context.colors.canvas : context.colors.surface,
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      child: ContrastSheet(
        title: title,
        actions: actions,
        canvas: canvas,
        child: child,
      ),
    ),
  );
}

/// The pill drag handle at the top of a sheet.
class ContrastSheetHandle extends StatelessWidget {
  /// A drag handle.
  const ContrastSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: ContrastSpace.md),
      child: Center(
        child: Container(
          width: ContrastSpace.xxl,
          height: ContrastSpace.xs,
          decoration: ShapeDecoration(
            color: context.colors.borderStrong,
            shape: ContrastShape.pill,
          ),
        ),
      ),
    ),
  );
}

/// The body of a [ContrastBottomSheet]: handle, header, scrolling content
/// and sticky actions. Use directly to embed a sheet layout (e.g. in a side
/// panel).
class ContrastSheet extends StatelessWidget {
  /// A sheet body.
  const ContrastSheet({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.canvas = false,
    this.showHandle = true,
  });

  /// The title.
  final String title;

  /// The content. It hugs its height and scrolls when taller than the
  /// space the sheet may take.
  final Widget child;

  /// Actions pinned under the content, full width, the primary first.
  final List<Widget> actions;

  /// Whether the sheet sits on the canvas colour (fields flip to white).
  final bool canvas;

  /// Whether to draw the drag handle.
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ContrastSurfaceScope(
      filled: canvas,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHandle) const ContrastSheetHandle(),
            Padding(
              // Start/end: in RTL the title sits on the 16dp start edge and
              // the close button on the end edge.
              padding: const EdgeInsetsDirectional.fromSTEB(
                ContrastSpace.lg,
                0,
                ContrastSpace.xs,
                ContrastSpace.sm,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: ContrastSize.minTouch,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: context.type.titleLarge.emphasized,
                        ),
                      ),
                    ),
                    if (canPop)
                      ContrastIconButton(
                        icon: ContrastIcons.close,
                        semanticLabel: 'Close',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                  ],
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  ContrastSpace.lg,
                  0,
                  ContrastSpace.lg,
                  actions.isEmpty
                      ? ContrastSpace.xl + bottom
                      : ContrastSpace.lg,
                ),
                child: child,
              ),
            ),
            if (actions.isNotEmpty)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: context.colors.borderSubtle),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    ContrastSpace.lg,
                    ContrastSpace.md,
                    ContrastSpace.lg,
                    ContrastSpace.md + bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) ContrastSpace.gapSm,
                        actions[i],
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A linear progress bar, determinate or indeterminate.
///
/// Use for: uploads, downloads, multi-second tasks, and completion of a
/// known amount (profile 60% complete). Don't use for: steps in a flow (use
/// [ContrastStepIndicator]) or short unknown waits in a control (use
/// [ContrastSpinner]).
///
/// Anatomy: optional [label] and percentage above a 4dp track.
///
/// Tokens: [ContrastSize.progressTrack], [ContrastColors.textPrimary]
/// (indicator), [ContrastColors.borderSubtle] (track), [ContrastRadius.full].
class ContrastProgressBar extends StatelessWidget {
  /// A progress bar; null [value] is indeterminate.
  const ContrastProgressBar({super.key, this.value, this.label});

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// An optional label ("Uploading photo").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final pct = v == null ? null : '${(v * 100).round()}%';
    final reduced = ContrastMotion.reduced(context);
    return Semantics(
      label: label ?? 'Progress',
      value: pct ?? 'In progress',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || pct != null) ...[
            Row(
              children: [
                if (label != null)
                  Expanded(child: Text(label!, style: context.type.bodyMedium)),
                if (pct != null)
                  Text(pct, style: context.type.labelMedium.tabular),
              ],
            ),
            ContrastSpace.gapSm,
          ],
          LinearProgressIndicator(value: v ?? (reduced ? 0.3 : null)),
        ],
      ),
    );
  }
}

/// A circular spinner for short, unknown waits.
///
/// Use for: loading a section or a button action under ~3s. Don't use
/// for: full-page loading of known layouts (use [ContrastSkeleton]) or
/// measurable progress (use [ContrastProgressBar]).
///
/// Tokens: [ContrastSize.iconMd], [ContrastStroke.strong],
/// [ContrastColors.textPrimary].
class ContrastSpinner extends StatelessWidget {
  /// A spinner announced as [semanticLabel].
  const ContrastSpinner({
    super.key,
    this.size = ContrastSize.iconMd,
    this.semanticLabel = 'Loading',
  });

  /// The diameter.
  final double size;

  /// What screen readers announce.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    liveRegion: true,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: ContrastStroke.strong,
        value: ContrastMotion.reduced(context) ? 0.75 : null,
      ),
    ),
  );
}

/// A placeholder shape shown while content loads. It pulses gently and
/// stays still when reduce-motion is on.
///
/// Use for: first loads of known layouts (lists, cards, profiles). Don't
/// use for: actions (use [ContrastSpinner] in the button) or loads under
/// ~300ms (show nothing).
///
/// Tokens: [ContrastColors.skeleton], [ContrastRadius.sm],
/// [ContrastMotion.loop].
class ContrastSkeleton extends StatefulWidget {
  /// A block of [width] × [height].
  const ContrastSkeleton({
    super.key,
    this.width,
    this.height = ContrastSpace.lg,
    this.radius = ContrastRadius.sm,
  });

  /// A circle of [size] (avatars).
  const ContrastSkeleton.circle({
    super.key,
    double size = ContrastSize.avatarMd,
  }) : width = size,
       height = size,
       radius = ContrastRadius.full;

  /// The width, or null to fill.
  final double? width;

  /// The height.
  final double height;

  /// The corner radius.
  final double radius;

  @override
  State<ContrastSkeleton> createState() => _ContrastSkeletonState();
}

class _ContrastSkeletonState extends State<ContrastSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: ContrastMotion.loop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ContrastMotion.reduced(context)) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.55).animate(_ctrl),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: context.colors.skeleton,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    ),
  );
}

/// The kind of an [ContrastEmptyState].
enum ContrastEmptyKind {
  /// Nothing here yet (first use) or no results.
  empty(ContrastIcons.empty),

  /// Something failed to load.
  error(ContrastIcons.error),

  /// No connection.
  offline(ContrastIcons.offline),

  /// A search or filter returned nothing.
  noResults(ContrastIcons.search);

  const ContrastEmptyKind(this.icon);

  /// The default icon.
  final ContrastIconData icon;
}

/// A centred message for empty, error, offline and no-results screens.
///
/// Use for: a list or page with nothing to show. Don't use for: errors in
/// part of a page (use [ContrastNotice]).
///
/// Anatomy: 48dp icon, [title] (what is going on), [message] (why and what
/// to do), one primary action ("Add item", "Retry", "Clear filters").
///
/// Tokens: [ContrastSize.iconXl], [ContrastTypography.titleLarge],
/// [ContrastTypography.bodyMedium], [ContrastSpace.xxxl].
class ContrastEmptyState extends StatelessWidget {
  /// An empty state.
  const ContrastEmptyState({
    super.key,
    required this.title,
    this.message,
    this.kind = ContrastEmptyKind.empty,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  /// What is going on ("No orders yet").
  final String title;

  /// Why, and what to do next.
  final String? message;

  /// The kind; sets the default icon.
  final ContrastEmptyKind kind;

  /// A custom icon.
  final ContrastIconData? icon;

  /// The single action label.
  final String? actionLabel;

  /// Called when the action is pressed.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      liveRegion: kind == ContrastEmptyKind.error,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ContrastSpace.xl,
          vertical: ContrastSpace.xxxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContrastIcon(
              icon ?? kind.icon,
              size: ContrastSize.iconXl,
              color: c.textPrimary,
            ),
            ContrastSpace.gapLg,
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: context.type.titleLarge,
              ),
            ),
            if (message != null) ...[
              ContrastSpace.gapSm,
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.type.bodyMedium.copyWith(color: c.textSecondary),
              ),
            ],
            if (actionLabel != null) ...[
              ContrastSpace.gapXl,
              ContrastButton(
                label: actionLabel!,
                onPressed: onAction,
                icon:
                    kind == ContrastEmptyKind.error ||
                        kind == ContrastEmptyKind.offline
                    ? ContrastIcons.refresh
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A short label that explains an icon or control on long-press/hover.
///
/// Use for: naming icon-only controls (already built into
/// [ContrastIconButton]) and abbreviations. Don't use for: essential
/// information or instructions (they are hidden on touch devices).
///
/// Shape: [ContrastRadius.tooltip] — a pill at one line, a rounded
/// rectangle when it wraps.
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastRadius.tooltip],
/// [ContrastTypography.bodySmall].
class ContrastTooltip extends StatelessWidget {
  /// A tooltip reading [message] on [child].
  const ContrastTooltip({
    super.key,
    required this.message,
    required this.child,
  });

  /// The text.
  final String message;

  /// The control it explains.
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(message: message, child: child);
}
