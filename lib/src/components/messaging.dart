// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/frosted.dart';
import '../foundations/icons.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'containers.dart';
import 'labels.dart';

/// The delivery state of one of my messages.
enum ContrastMessageStatus {
  /// On its way: a clock.
  sending,

  /// Delivered: a faded tick.
  sent,

  /// Read: a solid tick.
  read,
}

/// One message in a thread. Mine sit at the end on the inverse fill (white
/// on black); others sit at the start on the surface, with the author's
/// name and avatar in group threads. The corner toward the speaker is
/// tight, like a tail; it mirrors in RTL.
///
/// Use for: one message in a conversation. Don't use for: system notes
/// (use [ContrastChatNote]) or comments (use a list).
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastColors.surface],
/// [ContrastRadius.xl], [ContrastTypography.bodyMedium],
/// [ContrastTypography.labelSmall].
class ContrastChatBubble extends StatelessWidget {
  /// A bubble reading [text].
  const ContrastChatBubble({
    super.key,
    required this.text,
    required this.mine,
    this.time = '',
    this.author,
    this.role,
    this.avatar,
    this.attachment,
    this.status,
    this.grouped = false,
  });

  /// The message.
  final String text;

  /// Whether I sent it.
  final bool mine;

  /// The time, already formatted; empty on all but the last of a run.
  final String time;

  /// The author, shown above the first bubble of someone else's run.
  final String? author;

  /// The author's role ("Seller"), after the name.
  final String? role;

  /// The author's photo; initials without one.
  final ImageProvider? avatar;

  /// A picture or card above the text.
  final Widget? attachment;

  /// The delivery state of my message.
  final ContrastMessageStatus? status;

  /// A follow-on bubble from the same sender: no name or avatar, a tighter
  /// gap.
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final fg = mine ? c.onSurfaceInverse : c.textPrimary;
    final meta = mine
        ? c.onSurfaceInverse.withValues(alpha: ContrastOpacity.secondary)
        : c.textSecondary;
    const r = Radius.circular(ContrastRadius.xl);
    const tight = Radius.circular(ContrastRadius.sm);
    final showMeta = time.isNotEmpty || (mine && status != null);
    final statusIcon = switch (status) {
      ContrastMessageStatus.sending => ContrastIcons.time,
      ContrastMessageStatus.sent ||
      ContrastMessageStatus.read => ContrastIcons.check,
      null => null,
    };
    final statusWord = switch (status) {
      ContrastMessageStatus.sending => 'sending',
      ContrastMessageStatus.sent => 'sent',
      ContrastMessageStatus.read => 'read',
      null => null,
    };
    // Measured, so the time can sit at the end of a bubble that hugs its
    // text; an attachment may not support that, so it keeps its own width.
    final hug = attachment == null;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (author != null && !mine && !grouped)
          Padding(
            padding: const EdgeInsets.only(bottom: ContrastSpace.xs),
            child: Text.rich(
              TextSpan(
                text: author,
                style: t.labelMedium.emphasized,
                children: [
                  if (role != null)
                    TextSpan(
                      text: '  ·  $role',
                      style: t.bodySmall.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        if (attachment != null) ...[attachment!, ContrastSpace.gapXs],
        if (text.isNotEmpty)
          Text(text, style: t.bodyMedium.copyWith(color: fg)),
        if (showMeta)
          Align(
            // At the end of the bubble, which still hugs its text.
            alignment: hug
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            widthFactor: hug ? null : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (time.isNotEmpty)
                  Text(time, style: t.labelSmall.copyWith(color: meta)),
                if (mine && statusIcon != null) ...[
                  ContrastSpace.gapXs,
                  Opacity(
                    opacity: status == ContrastMessageStatus.read
                        ? 1
                        : ContrastOpacity.secondary,
                    child: ContrastIcon(
                      statusIcon,
                      size: ContrastSize.iconXs,
                      color: c.onSurfaceInverse,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
    final content = hug ? IntrinsicWidth(child: words) : words;
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: ContrastSize.bubbleMax),
      padding: EdgeInsets.fromLTRB(
        ContrastSpace.md,
        ContrastSpace.sm,
        ContrastSpace.md,
        showMeta ? ContrastSpace.xs : ContrastSpace.sm,
      ),
      decoration: BoxDecoration(
        color: mine ? c.surfaceInverse : c.surface,
        borderRadius: BorderRadiusDirectional.only(
          topStart: r,
          topEnd: r,
          bottomStart: mine ? r : tight,
          bottomEnd: mine ? tight : r,
        ),
      ),
      child: content,
    );
    return Semantics(
      container: true,
      label: [
        mine ? 'You' : (author ?? 'Message'),
        if (!mine && role != null) role!,
        text,
        if (time.isNotEmpty) time,
        if (statusWord != null) statusWord,
      ].join(', '),
      excludeSemantics: attachment == null,
      child: Padding(
        padding: EdgeInsets.only(
          top: grouped ? ContrastSpace.xxs : ContrastSpace.xs,
          bottom: grouped ? 0 : ContrastSpace.xs,
        ),
        child: Row(
          mainAxisAlignment: mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine && author != null) ...[
              grouped
                  ? const SizedBox(width: ContrastSize.avatarXs)
                  : ContrastAvatar(
                      name: author!,
                      image: avatar,
                      size: ContrastSize.avatarXs,
                    ),
              ContrastSpace.gapSm,
            ],
            Flexible(child: bubble),
          ],
        ),
      ),
    );
  }
}

/// "Someone is typing": three dots pulsing in a bubble, still under reduce
/// motion, with an optional label announced as a live region.
///
/// Tokens: [ContrastColors.surface], [ContrastSize.dot],
/// [ContrastOpacity.pulseRest],
/// [ContrastMotion.loop].
class ContrastTypingIndicator extends StatefulWidget {
  /// A typing indicator.
  const ContrastTypingIndicator({super.key, this.label});

  /// "Sam is typing…", read by screen readers and shown beside the dots.
  final String? label;

  @override
  State<ContrastTypingIndicator> createState() =>
      _ContrastTypingIndicatorState();
}

class _ContrastTypingIndicatorState extends State<ContrastTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ContrastMotion.loop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ContrastMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      label: widget.label ?? 'Typing',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ContrastSpace.xs),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(ContrastSpace.md),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: ContrastRadius.xlAll,
              ),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) ContrastSpace.gapXs,
                      Opacity(
                        opacity: ContrastMotion.reduced(context)
                            ? 1
                            : ContrastOpacity.pulseRest +
                                  (1 - ContrastOpacity.pulseRest) *
                                      (1 - ((_c.value * 3 - i) % 3).clamp(0, 1))
                                          .abs(),
                        child: Container(
                          width: ContrastSize.dot,
                          height: ContrastSize.dot,
                          decoration: BoxDecoration(
                            color: c.textSecondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (widget.label != null) ...[
              ContrastSpace.gapSm,
              Flexible(
                child: Text(
                  widget.label!,
                  style: context.type.bodySmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The message composer: one white rounded body, 28dp at its corners, with an
/// optional attach button inside its start, a field that grows to [maxLines]
/// and a round send button inside its end, solid once there is text. Send
/// mirrors in RTL. While a reply is being written, Stop takes its place.
///
/// Set [docked] to put it at the foot of a thread: a frosted strip the
/// messages scroll under, with the safe area below.
///
/// Use for: the bottom of a conversation. Don't use for: forms (use
/// [ContrastTextField]) or search (use [ContrastSearchField]).
///
/// Tokens: [ContrastColors.surface], [ContrastRadius.xxxl],
/// [ContrastSize.iconButton], [ContrastOpacity.frosted],
/// [ContrastIcons.send].
class ContrastChatComposer extends StatefulWidget {
  /// A composer that calls [onSend] with the trimmed text.
  const ContrastChatComposer({
    super.key,
    required this.onSend,
    this.onAttach,
    this.hint = 'Message',
    this.controller,
    this.maxLines = 4,
    this.onStop,
    this.docked = false,
  });

  /// Called with the text when sent; the field then clears.
  final ValueChanged<String> onSend;

  /// Shows an attach button when set.
  final VoidCallback? onAttach;

  /// The placeholder.
  final String hint;

  /// An optional controller.
  final TextEditingController? controller;

  /// How tall the field grows before it scrolls.
  final int maxLines;

  /// Stops a reply that is being written. While set, it replaces send.
  final VoidCallback? onStop;

  /// Draws the frosted strip around the composer.
  final bool docked;

  @override
  State<ContrastChatComposer> createState() => _ContrastChatComposerState();
}

class _ContrastChatComposerState extends State<ContrastChatComposer> {
  TextEditingController? _own;
  TextEditingController get _ctrl =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: ContrastRadius.xxxlAll,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: ContrastSpace.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (widget.onAttach != null)
              ContrastIconButton(
                icon: ContrastIcons.add,
                semanticLabel: 'Attach',
                onPressed: widget.onAttach,
              ),
            Expanded(
              child: Semantics(
                label: widget.hint,
                textField: true,
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: widget.maxLines,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  style: t.bodyMedium.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: t.bodyMedium.copyWith(color: c.textSecondary),
                    filled: false,
                    constraints: const BoxConstraints(
                      minHeight: ContrastSize.minTouch,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: ContrastSpace.md,
                      vertical:
                          (ContrastSize.minTouch - ContrastSpace.lgPlus) / 2,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _ctrl,
              builder: (context, value, _) {
                final ready = value.text.trim().isNotEmpty;
                final stop = widget.onStop;
                return ContrastIconButton(
                  icon: stop == null ? ContrastIcons.send : ContrastIcons.stop,
                  semanticLabel: stop == null ? 'Send' : 'Stop',
                  variant: ContrastIconButtonVariant.filled,
                  onPressed: stop ?? (ready ? _send : null),
                );
              },
            ),
          ],
        ),
      ),
    );
    if (!widget.docked) return body;
    return ContrastFrosted(
      child: ColoredBox(
        color: c.canvas.withValues(alpha: ContrastOpacity.frosted),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ContrastSpace.md,
            ContrastSpace.sm,
            ContrastSpace.md,
            ContrastSpace.sm + MediaQuery.paddingOf(context).bottom,
          ),
          child: body,
        ),
      ),
    );
  }
}

/// A centred note in a thread: a date, "Alex joined", a system message.
///
/// Use for: what happened in a conversation that nobody said. Don't use for:
/// messages (use [ContrastChatBubble]) or warnings (use [ContrastNotice]).
///
/// Tokens: [ContrastColors.surface], [ContrastColors.borderSubtle],
/// [ContrastTypography.bodySmall], [ContrastRadius.control].
class ContrastChatNote extends StatelessWidget {
  /// A note reading [text].
  const ContrastChatNote({super.key, required this.text, this.icon});

  /// The note, in a few words.
  final String text;

  /// An optional leading icon.
  final ContrastIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ContrastSpace.md),
      child: Center(
        heightFactor: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ContrastSpace.md,
            vertical: ContrastSpace.xs,
          ),
          decoration: BoxDecoration(
            color: c.surface,
            // Half the one-line height: a pill at one line, rounded when it
            // wraps.
            borderRadius: ContrastRadius.xlAll,
            border: Border.all(color: c.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                ContrastIcon(
                  icon!,
                  size: ContrastSize.iconXs,
                  color: c.textSecondary,
                ),
                ContrastSpace.gapXs,
              ],
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: context.type.bodySmall.copyWith(
                    color: c.textSecondary,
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

/// Ready answers above the composer: one tap sends one.
///
/// Use for: 2–6 short replies the user is likely to type. Don't use for:
/// filters (use [ContrastChip]) or navigation.
///
/// Anatomy: white 48dp pills with a hairline in one row that scrolls
/// sideways, or in wrapping rows with [wrap].
///
/// Tokens: [ContrastSize.minTouch], [ContrastColors.borderSubtle],
/// [ContrastTypography.labelLarge], [ContrastSpace.sm].
class ContrastQuickReplies extends StatelessWidget {
  /// One pill per option.
  const ContrastQuickReplies({
    super.key,
    required this.options,
    required this.onSelected,
    this.wrap = false,
    this.padding = const EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
  });

  /// The replies, most likely first.
  final List<String> options;

  /// Called with the tapped reply.
  final ValueChanged<String> onSelected;

  /// Wraps into rows instead of scrolling.
  final bool wrap;

  /// The space at the sides; the row scrolls under it.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final pills = [for (final o in options) _pill(context, o)];
    return wrap
        ? Padding(
            padding: padding,
            child: Wrap(
              spacing: ContrastSpace.sm,
              runSpacing: ContrastSpace.sm,
              children: pills,
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: padding,
            child: Row(
              children: [
                for (var i = 0; i < pills.length; i++) ...[
                  if (i > 0) ContrastSpace.gapSm,
                  pills[i],
                ],
              ],
            ),
          );
  }

  Widget _pill(BuildContext context, String option) {
    final c = context.colors;
    return ContrastFocusHost(
      builder: (context, node) => Semantics(
        button: true,
        child: Material(
          color: c.surface,
          shape: StadiumBorder(side: BorderSide(color: c.borderSubtle)),
          clipBehavior: Clip.antiAlias,
          // contrast-ignore: raw-gesture — Semantics(button:) is above.
          child: InkWell(
            focusNode: node,
            onTap: () => onSelected(option),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: ContrastSize.minTouch,
                minWidth: ContrastSize.minTouch,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ContrastSpace.lg,
                  vertical: ContrastSpace.xs,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(option, style: context.type.labelLarge),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A conversation in an inbox: who, the last message, when, and how many are
/// unread.
///
/// Use for: a list of threads. Don't use for: other lists (use
/// [ContrastListTile]).
///
/// States: read (quiet preview), [unread] (ink preview and time, a solid
/// count), [muted] (a bell), focused, pressed.
///
/// Tokens: [ContrastSize.avatarLg], [ContrastTypography.labelLarge],
/// [ContrastTypography.bodySmall], [ContrastSpace.md].
class ContrastConversationTile extends StatelessWidget {
  /// A thread with [title].
  const ContrastConversationTile({
    super.key,
    required this.title,
    required this.preview,
    required this.time,
    required this.onTap,
    this.image,
    this.icon,
    this.unread = 0,
    this.tag,
    this.muted = false,
  });

  /// The person or group.
  final String title;

  /// The last message, on one line.
  final String preview;

  /// When it arrived, already formatted.
  final String time;

  /// Opens the thread.
  final VoidCallback onTap;

  /// A photo; initials without one.
  final ImageProvider? image;

  /// A glyph in place of a person (a channel, an order).
  final ContrastIconData? icon;

  /// How many messages are unread.
  final int unread;

  /// A short label before the preview ("Order").
  final String? tag;

  /// Whether its notifications are off.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final fresh = unread > 0;
    final quiet = t.bodySmall.copyWith(
      color: fresh ? c.textPrimary : c.textSecondary,
    );
    return Semantics(
      container: true,
      button: true,
      label: [
        title,
        if (fresh) '$unread unread',
        ?tag,
        preview,
        time,
        if (muted) 'muted',
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: ContrastFocusHost(
        shape: ContrastShape.container,
        // contrast-ignore: raw-gesture — semantics are set above.
        builder: (context, node) => InkWell(
          focusNode: node,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ContrastSpace.lg,
              vertical: ContrastSpace.md,
            ),
            child: Row(
              children: [
                if (icon != null)
                  ContrastIconBubble(
                    icon: icon!,
                    size: ContrastSize.avatarLg,
                    iconSize: ContrastSize.iconMd,
                  )
                else
                  ContrastAvatar(
                    name: title,
                    image: image,
                    size: ContrastSize.avatarLg,
                  ),
                ContrastSpace.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: fresh
                                  ? t.labelLarge.emphasized
                                  : t.labelLarge,
                            ),
                          ),
                          ContrastSpace.gapSm,
                          Text(time, style: quiet),
                        ],
                      ),
                      ContrastSpace.gapXs,
                      Row(
                        children: [
                          if (tag != null) ...[
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: ContrastSize.barPill,
                              ),
                              child: ContrastTag(label: tag!),
                            ),
                            ContrastSpace.gapSm,
                          ],
                          Expanded(
                            child: Text(
                              preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: quiet,
                            ),
                          ),
                          if (muted) ...[
                            ContrastSpace.gapXs,
                            ContrastIcon(
                              ContrastIcons.notificationsOff,
                              size: ContrastSize.iconXs,
                              color: c.textSecondary,
                            ),
                          ],
                          if (fresh) ...[
                            ContrastSpace.gapSm,
                            Badge(
                              label: Text(
                                ContrastFormat.badgeCount(unread),
                                style: t.labelSmall.emphasized.tabular,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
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
