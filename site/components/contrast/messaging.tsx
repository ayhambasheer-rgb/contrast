"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { IconButton } from "./buttons";
import { IconBubble } from "./containers";
import { Avatar, Tag, badgeCount } from "./labels";
import { useWords } from "./scope";

export type MessageStatus = "sending" | "sent" | "read";

export interface ChatBubbleProps {
  text: string;
  /** Mine: at the end on the inverse fill. Others: at the start on the surface. */
  mine?: boolean;
  time?: string;
  /** Group threads: the author's name and avatar. */
  author?: string;
  /** The author's role ("Seller"), after the name. */
  role?: string;
  /** The author's photo; initials without one. */
  avatar?: string;
  /** A picture or card above the text. */
  attachment?: React.ReactNode;
  status?: MessageStatus;
  /** A follow-up from the same person: no name, tighter gap. */
  grouped?: boolean;
  className?: string;
}

/** ContrastChatBubble: one message; the corner toward the speaker is tight, like a tail (mirrors in RTL). */
export function ChatBubble({ text, mine, time = "", author, role, avatar, attachment, status, grouped, className }: ChatBubbleProps) {
  const say = useWords();
  const showMeta = !!time || (mine && !!status);
  const statusIcon = status === "sending" ? "time" : status ? "check" : null;
  const label = [mine ? say("You") : author ?? say("Message"), mine ? null : role, text, time || null, status ? say(status) : null].filter(Boolean).join(", ");
  return (
    <div role="group" aria-label={label} className={cn("flex items-end gap-sm", mine ? "justify-end" : "justify-start", grouped ? "mt-xxs" : "my-xs", className)}>
      {!mine && author && (grouped ? <span className="w-[28px] shrink-0" /> : <Avatar name={author} image={avatar} size={28} decorative />)}
      <div
        aria-hidden={attachment ? undefined : true}
        className={cn(
          "max-w-[280px] px-md pt-sm",
          showMeta ? "pb-xs" : "pb-sm",
          "rounded-xl",
          mine ? "rounded-ee-[4px] bg-surface-inverse text-on-surface-inverse" : "rounded-es-[4px] bg-surface text-text-primary",
        )}
      >
        {author && !mine && !grouped && (
          <p className="pb-xs text-label-medium font-bold">
            {author}
            {role && <span className="text-body-small text-text-secondary"> · {role}</span>}
          </p>
        )}
        {attachment && <div className="mb-xs overflow-hidden rounded-container">{attachment}</div>}
        {text && <p className="text-body-medium">{text}</p>}
        {showMeta && (
          <p className={cn("flex items-center justify-end gap-xs text-label-small font-regular tabular", mine ? "opacity-[var(--opacity-secondary)]" : "text-text-secondary")}>
            {time}
            {mine && statusIcon && <Icon name={statusIcon} size={16} className={status === "read" ? "" : "opacity-[var(--opacity-secondary)]"} />}
          </p>
        )}
      </div>
    </div>
  );
}

/** ContrastTypingIndicator: three dots pulsing in a bubble (still under reduce motion). */
export function TypingIndicator({ label, className }: { label?: string; className?: string }) {
  return (
    <div className={cn("flex items-center gap-sm", className)}>
      <span aria-hidden className="inline-flex h-[30px] items-center gap-xs rounded-xl bg-surface px-md">
        {[0, 1, 2].map((i) => (
          <span
            key={i}
            className="size-[6px] rounded-full bg-text-secondary animate-[contrast-typing_var(--motion-loop)_infinite] motion-reduce:animate-none motion-reduce:opacity-60"
            style={{ animationDelay: `${i * 160}ms` }}
          />
        ))}
      </span>
      {label && (
        <span role="status" aria-live="polite" className="text-body-small text-text-secondary">
          {label}
        </span>
      )}
    </div>
  );
}

export interface ChatComposerProps {
  onSend: (text: string) => void;
  onAttach?: () => void;
  /** Stops a reply that is being written; while set, it replaces send. */
  onStop?: () => void;
  hint?: string;
  maxLines?: number;
  /** Draws the frosted strip around the composer, for the foot of a thread. */
  docked?: boolean;
  className?: string;
}

/** ContrastChatComposer: one rounded body — attach, a field that grows, and a round send button, solid only with text. */
export function ChatComposer({ onSend, onAttach, onStop, hint = "Message", maxLines = 4, docked, className }: ChatComposerProps) {
  const say = useWords();
  const [text, setText] = React.useState("");
  const ref = React.useRef<HTMLTextAreaElement>(null);
  const send = () => {
    const t = text.trim();
    if (!t) return;
    onSend(t);
    setText("");
    ref.current?.focus();
  };
  React.useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    el.style.height = "auto";
    el.style.height = `${Math.min(el.scrollHeight, 20 * maxLines + 28)}px`;
  }, [text, maxLines]);
  const body = (
    <div className={cn("flex items-end rounded-xxxl border border-border-control bg-surface text-text-primary has-[textarea:focus-visible]:border-border-selected", !docked && className)}>
      {onAttach && <IconButton icon="add" semanticLabel={say("Attach")} onClick={onAttach} noTooltip />}
      <textarea
        ref={ref}
        rows={1}
        value={text}
        aria-label={say(hint)}
        placeholder={say(hint)}
        onChange={(e) => setText(e.target.value)}
        onKeyDown={(e) => {
          if (e.key === "Enter" && !e.shiftKey) {
            e.preventDefault();
            send();
          }
        }}
        className={cn("min-h-[48px] min-w-0 flex-1 resize-none bg-transparent py-[14px] pe-md text-body-medium outline-none placeholder:text-text-secondary focus-visible:outline-none", onAttach ? "ps-xs" : "ps-lg")}
      />
      <IconButton icon={onStop ? "stop" : "send"} semanticLabel={say(onStop ? "Stop" : "Send")} variant="filled" disabled={!onStop && !text.trim()} onClick={onStop ?? send} noTooltip />
    </div>
  );
  if (!docked) return body;
  return <div className={cn("bg-[color-mix(in_srgb,var(--canvas)_85%,transparent)] px-md pt-sm pb-[max(8px,env(safe-area-inset-bottom))] backdrop-blur-[16px]", className)}>{body}</div>;
}

/** ContrastChatNote: a date or an event in a thread. */
export function ChatNote({ text, icon, className }: { text: string; icon?: ContrastIconName; className?: string }) {
  return (
    <div className={cn("flex justify-center py-md", className)}>
      <span className="inline-flex items-center gap-xs rounded-xl border border-border-subtle bg-surface px-md py-xs text-center text-body-small text-text-secondary">
        {icon && <Icon name={icon} size={16} />}
        {text}
      </span>
    </div>
  );
}

/** ContrastQuickReplies: ready answers above the composer; one tap sends one. */
export function QuickReplies({ options, onSelect, wrap, className }: { options: string[]; onSelect: (o: string) => void; wrap?: boolean; className?: string }) {
  const say = useWords();
  return (
    <div role="group" aria-label={say("Quick replies")} className={cn("flex gap-sm", wrap ? "flex-wrap" : "scrollbar-none overflow-x-auto p-xs -m-xs", className)}>
      {options.map((o) => (
        <button key={o} type="button" onClick={() => onSelect(o)} className="state-layer min-h-[48px] shrink-0 rounded-control border border-border-control bg-surface px-lg text-label-large text-text-primary">
          {o}
        </button>
      ))}
    </div>
  );
}

export interface ConversationTileProps {
  title: string;
  preview: string;
  time: string;
  onClick?: () => void;
  image?: string;
  /** A glyph in place of a person (a channel, an order). */
  icon?: ContrastIconName;
  unread?: number;
  tag?: string;
  muted?: boolean;
  className?: string;
}

/** ContrastConversationTile: one thread in an inbox — who, the last message, when, how many unread. */
export function ConversationTile({ title, preview, time, onClick, image, icon, unread = 0, tag, muted, className }: ConversationTileProps) {
  const fresh = unread > 0;
  return (
    <button
      type="button"
      onClick={onClick}
      aria-label={[title, fresh ? `${unread} unread` : null, tag, preview, time, muted ? "muted" : null].filter(Boolean).join(", ")}
      className={cn("state-layer flex w-full items-center gap-md rounded-container px-lg py-md text-start text-text-primary", className)}
    >
      {icon ? <IconBubble icon={icon} size={56} iconSize={24} /> : <Avatar name={title} image={image} size={56} decorative />}
      <span className="flex min-w-0 flex-1 flex-col gap-xs">
        <span className="flex items-baseline gap-sm">
          <span className={cn("min-w-0 flex-1 truncate text-label-large", fresh && "font-bold")}>{title}</span>
          <span className={cn("tabular text-body-small", !fresh && "text-text-secondary")}>{time}</span>
        </span>
        <span className="flex items-center gap-sm">
          {tag && <Tag label={tag} />}
          <span className={cn("min-w-0 flex-1 truncate text-body-small", !fresh && "text-text-secondary")}>{preview}</span>
          {muted && <Icon name="notificationsOff" size={16} className="text-text-secondary" />}
          {fresh && <span className="tabular inline-flex h-[16px] min-w-[16px] items-center justify-center rounded-full bg-selected px-xs text-label-small font-bold text-on-selected">{badgeCount(unread)}</span>}
        </span>
      </span>
    </button>
  );
}
