// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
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
/// (use a centred [Text] in secondary ink) or comments (use a list).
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

  /// The delivery state of my message.
  final ContrastMessageStatus? status;

  /// A follow-on bubble from the same sender: no name or avatar, a tighter
  /// gap.
  final bool grouped;

  static const double _maxWidth = 280;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final fg = mine ? c.onSurfaceInverse : c.textPrimary;
    final meta = mine ? c.onSurfaceInverse : c.textSecondary;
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
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      padding: EdgeInsets.fromLTRB(
        ContrastSpace.md,
        ContrastSpace.sm,
        ContrastSpace.md,
        showMeta ? ContrastSpace.xs : ContrastSpace.sm,
      ),
      decoration: BoxDecoration(
        color: mine ? c.surfaceInverse : c.surface,
        border: mine ? null : Border.all(color: c.borderSubtle),
        borderRadius: BorderRadiusDirectional.only(
          topStart: r,
          topEnd: r,
          bottomStart: mine ? r : tight,
          bottomEnd: mine ? tight : r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (author != null && !mine && !grouped)
            Padding(
              padding: const EdgeInsets.only(bottom: ContrastSpace.xxs),
              child: Text(author!, style: t.labelMedium.emphasized),
            ),
          Text(text, style: t.bodyMedium.copyWith(color: fg)),
          if (showMeta)
            Padding(
              padding: const EdgeInsets.only(top: ContrastSpace.xxs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (time.isNotEmpty)
                    Text(time, style: t.labelSmall.copyWith(color: meta)),
                  if (mine && statusIcon != null) ...[
                    ContrastSpace.gapXs,
                    Opacity(
                      opacity: status == ContrastMessageStatus.read ? 1 : 0.6,
                      child: ContrastIcon(
                        statusIcon,
                        size: ContrastSize.iconXs,
                        color: meta,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: [
        mine ? 'You' : (author ?? 'Message'),
        text,
        if (time.isNotEmpty) time,
        if (statusWord != null) statusWord,
      ].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: grouped ? ContrastSpace.xxs : ContrastSpace.sm,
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
                  : ContrastAvatar(name: author!, size: ContrastSize.avatarXs),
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
/// Tokens: [ContrastColors.surface], [ContrastSize.pageDot],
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
                border: Border.all(color: c.borderSubtle),
                borderRadius: ContrastRadius.controlAll,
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
                            : 0.3 +
                                  0.7 *
                                      (1 - ((_c.value * 3 - i) % 3).clamp(0, 1))
                                          .abs(),
                        child: Container(
                          width: ContrastSize.pageDot,
                          height: ContrastSize.pageDot,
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

/// The message composer: an optional attach button, a filled pill field
/// that grows to [maxLines], and a solid circular send button that is
/// enabled only when there is text. Send mirrors in RTL.
///
/// Use for: the bottom of a conversation. Don't use for: forms (use
/// [ContrastTextField]) or search (use [ContrastSearchField]).
///
/// Tokens: [ContrastColors.surfaceMuted], [ContrastRadius.xxxl],
/// [ContrastSize.controlLg], [ContrastIcons.send].
class ContrastChatComposer extends StatefulWidget {
  /// A composer that calls [onSend] with the trimmed text.
  const ContrastChatComposer({
    super.key,
    required this.onSend,
    this.onAttach,
    this.hint = 'Message',
    this.controller,
    this.maxLines = 5,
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
    OutlineInputBorder pill(BorderSide side) => OutlineInputBorder(
      borderRadius: ContrastRadius.xxxlAll,
      borderSide: side,
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _ctrl,
      builder: (context, value, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (widget.onAttach != null)
            ContrastIconButton(
              icon: ContrastIcons.attach,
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
                style: context.type.bodyLarge.copyWith(color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  fillColor: ContrastSurfaceScope.fieldFill(context),
                  constraints: const BoxConstraints(
                    minHeight: ContrastSize.minTouch,
                  ),
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: ContrastSpace.lg,
                    vertical: ContrastSpace.md,
                  ),
                  border: pill(BorderSide.none),
                  enabledBorder: pill(BorderSide.none),
                  focusedBorder: pill(
                    BorderSide(
                      color: c.borderSelected,
                      width: ContrastStroke.strong,
                    ),
                  ),
                ),
              ),
            ),
          ),
          ContrastSpace.gapSm,
          ContrastIconButton(
            icon: ContrastIcons.send,
            semanticLabel: 'Send',
            variant: ContrastIconButtonVariant.filled,
            onPressed: value.text.trim().isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
