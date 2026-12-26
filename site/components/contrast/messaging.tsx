"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon } from "./icon";
import { Avatar } from "./labels";
import { IconButton } from "./buttons";

export type MessageStatus = "sending" | "sent" | "read";

export interface ChatBubbleProps {
  text: string;
  /** Mine: at the end on the inverse fill. Others: at the start on the surface. */
  mine?: boolean;
  time?: string;
  /** Group threads: the author's name and avatar. */
  author?: string;
  status?: MessageStatus;
  /** A follow-up from the same person: no name, tighter gap. */
  grouped?: boolean;
  className?: string;
}

/** ContrastChatBubble: one message; the corner toward the speaker is tight, like a tail (mirrors in RTL). */
export function ChatBubble({ text, mine, time = "", author, status, grouped, className }: ChatBubbleProps) {
  const showMeta = !!time || (mine && !!status);
  const statusIcon = status === "sending" ? "time" : status ? "check" : null;
  const label = [mine ? "You" : author ?? "Message", text, time || null, status ? (status === "read" ? "read" : status) : null].filter(Boolean).join(", ");
  return (
    <div role="group" aria-label={label} className={cn("flex items-end gap-sm", mine ? "justify-end" : "justify-start", grouped ? "mt-xxs" : "mt-sm", className)}>
      {!mine && author && (grouped ? <span className="w-[24px] shrink-0" /> : <Avatar name={author} size={24} decorative />)}
      <div
        aria-hidden
        className={cn(
          "max-w-[280px] px-md pt-sm",
          showMeta ? "pb-xs" : "pb-sm",
          "rounded-[20px]",
          mine ? "rounded-ee-[4px] bg-surface-inverse text-on-surface-inverse" : "rounded-es-[4px] border border-border-subtle bg-surface text-text-primary",
        )}
      >
        {author && !mine && !grouped && <p className="pb-xxs text-label-medium font-bold">{author}</p>}
        <p className="text-body-medium">{text}</p>
        {showMeta && (
          <p className={cn("flex items-center gap-xs pt-xxs text-label-small tabular", mine ? "text-on-surface-inverse" : "text-text-secondary")}>
            {time}
            {mine && statusIcon && <Icon name={statusIcon} size={16} className={status === "read" ? "" : "opacity-60"} />}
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
      <span aria-hidden className="inline-flex h-[36px] items-center gap-[5px] rounded-control border border-border-subtle bg-surface px-md">
        {[0, 1, 2].map((i) => (
          <span
            key={i}
            className="size-[8px] rounded-full bg-text-secondary animate-[contrast-typing_var(--motion-loop)_infinite] motion-reduce:animate-none motion-reduce:opacity-60"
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
  hint?: string;
  maxLines?: number;
  className?: string;
}

/** ContrastChatComposer: attach, a pill field that grows, and a solid send disc enabled only with text. */
export function ChatComposer({ onSend, onAttach, hint = "Message", maxLines = 5, className }: ChatComposerProps) {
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
    el.style.height = `${Math.min(el.scrollHeight, 24 * maxLines + 24)}px`;
  }, [text, maxLines]);
  return (
    <div className={cn("flex items-end gap-sm", className)}>
      {onAttach && <IconButton icon="attach" semanticLabel="Attach" onClick={onAttach} />}
      <textarea
        ref={ref}
        rows={1}
        value={text}
        aria-label={hint}
        placeholder={hint}
        onChange={(e) => setText(e.target.value)}
        onKeyDown={(e) => {
          if (e.key === "Enter" && !e.shiftKey) {
            e.preventDefault();
            send();
          }
        }}
        className="min-h-[48px] flex-1 resize-none rounded-[24px] bg-[var(--field-fill,var(--surface-muted))] px-lg py-md text-body-large leading-[1.5] outline-none placeholder:text-text-secondary focus-visible:outline-none focus:ring-2 focus:ring-inset focus:ring-border-selected"
      />
      <IconButton icon="send" semanticLabel="Send" variant="filled" disabled={!text.trim()} onClick={send} noTooltip />
    </div>
  );
}
