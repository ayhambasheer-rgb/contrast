import 'package:flutter/material.dart';

import '../foundations/icons.dart';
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
/// Tokens: [ContrastRadius.lg], [ContrastStroke.hairline],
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
            child: Icon(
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
          borderRadius: ContrastRadius.lgAll,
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
/// action (typically Undo). Duration 4s, 10s with an action; never for
/// critical information.
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastRadius.lg],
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
                Icon(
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
/// Anatomy: [title] (a question or statement), [message] (consequence),
/// actions at the end: a secondary dismiss and one primary (or destructive)
/// confirm whose label repeats the verb ("Delete", not "OK").
///
/// Tokens: [ContrastRadius.xl], [ContrastColors.surface],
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
  final IconData? icon;

  /// Asks the user to confirm; resolves true on confirm, false otherwise.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
  }) => _show(context, title, message, confirmLabel, cancelLabel, false);

  /// Asks the user to confirm an irreversible action. The confirm button is
  /// destructive and the title carries the warning icon.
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
        icon: destructive ? ContrastIcons.warning : null,
        actions: [
          ContrastButton(
            label: cancelLabel,
            variant: ContrastButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ContrastButton(
            label: confirmLabel,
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
      icon: icon == null ? null : Icon(icon, size: ContrastSize.iconLg),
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
      actionsPadding: const EdgeInsets.fromLTRB(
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
/// Anatomy: drag handle, [title] with a close button, scrollable content,
/// optional sticky actions. Dismiss by swipe, scrim tap, close or back.
///
/// Tokens: [ContrastRadius.sheet], [ContrastColors.surface],
/// [ContrastColors.scrim], [ContrastSpace.xl].
abstract final class ContrastBottomSheet {
  /// Shows a modal sheet; resolves with the value it is popped with.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    List<Widget> actions = const [],
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        ContrastSheet(title: title, actions: actions, child: child),
  );
}

/// The body of a [ContrastBottomSheet]: title row, content and actions.
/// Use directly to embed a sheet layout (e.g. in a side panel).
class ContrastSheet extends StatelessWidget {
  /// A sheet body.
  const ContrastSheet({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  /// The title.
  final String title;

  /// The content.
  final Widget child;

  /// Actions pinned under the content, full width.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ContrastSpace.xl,
              0,
              ContrastSpace.sm,
              ContrastSpace.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: context.type.titleLarge),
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
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.xl),
              child: child,
            ),
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(ContrastSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) ContrastSpace.gapSm,
                    actions[i],
                  ],
                ],
              ),
            )
          else
            ContrastSpace.gapXl,
        ],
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
  final IconData icon;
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
  final IconData? icon;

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
            Icon(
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
/// Tokens: [ContrastColors.surfaceInverse], [ContrastRadius.md],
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
