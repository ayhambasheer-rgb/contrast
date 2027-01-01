"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { IconButton } from "./buttons";
import { type ContrastIconName } from "./icon";
import { FrostedHeader, TopBar, type TopBarAction } from "./navigation";
import { useWords } from "./scope";

// The page structures an app repeats, as slots. Both fill their parent (a
// phone frame, or the viewport) and scroll inside.

export interface ListPageProps {
  title: string;
  onBack?: () => void;
  actions?: TopBarAction[];
  /** Fixed under the bar: a search field, a segmented control. */
  header?: React.ReactNode;
  children: React.ReactNode;
  /** Docked at the foot (ActionFooter). */
  bottomBar?: React.ReactNode;
  /** Floats over the foot of the content (ActionBar); the list scrolls clear of it. */
  floatingBar?: React.ReactNode;
  /** Keeps the bar on screen, frosted over the content. */
  pinned?: boolean;
  className?: string;
}

/** ContrastListPage: a titled page — a bar, an optional fixed header, a scrolling list and one bar at the foot. */
export function ListPage({ title, onBack, actions, header, children, bottomBar, floatingBar, pinned, className }: ListPageProps) {
  const ref = React.useRef<HTMLDivElement>(null);
  const foot = floatingBar ? "pb-[104px]" : "pb-xl";
  return (
    <div className={cn("relative flex h-full min-h-0 flex-col bg-canvas text-text-primary", className)}>
      {!pinned && <TopBar title={title} onBack={onBack} actions={actions} />}
      {!pinned && header && <div className="px-lg pb-sm">{header}</div>}
      <div ref={ref} className="scrollbar-none min-h-0 flex-1 overflow-y-auto">
        {pinned && <FrostedHeader title={title} onBack={onBack} actions={actions} scrollRoot={ref} />}
        <div className={cn("px-lg pt-xs", foot)}>{children}</div>
      </div>
      {bottomBar}
      {floatingBar && <div className="absolute inset-x-0 bottom-0 z-20">{floatingBar}</div>}
    </div>
  );
}

export interface DetailPageProps {
  /** The photo or gallery, full width; white buttons float over it. */
  media: React.ReactNode;
  children: React.ReactNode;
  mediaHeight?: number;
  onBack?: () => void;
  backIcon?: ContrastIconName;
  backLabel?: string;
  /** Buttons at the end of the bar; `onImage` is true while they float over the media. */
  actions?: (onImage: boolean) => React.ReactNode;
  floatingBar?: React.ReactNode;
  className?: string;
}

/** ContrastDetailPage: a page that opens with a photo; its bar frosts once the photo has passed. */
export function DetailPage({ media, children, mediaHeight = 320, onBack, backIcon = "back", backLabel = "Back", actions, floatingBar, className }: DetailPageProps) {
  const say = useWords();
  const [frosted, setFrosted] = React.useState(false);
  return (
    <div className={cn("relative h-full min-h-0 bg-canvas text-text-primary", className)}>
      <div className="scrollbar-none h-full overflow-y-auto" onScroll={(e) => setFrosted(e.currentTarget.scrollTop > mediaHeight - 64)}>
        <div style={{ height: mediaHeight }} className="overflow-hidden">
          {media}
        </div>
        <div className={cn("p-lg", floatingBar && "pb-[104px]")}>{children}</div>
      </div>
      <div className={cn("absolute inset-x-0 top-0 z-10 flex h-[64px] items-center justify-between px-md transition-colors duration-fast", frosted && "bg-[color-mix(in_srgb,var(--canvas)_85%,transparent)] backdrop-blur-[16px]")}>
        <IconButton icon={backIcon} semanticLabel={say(backLabel)} variant="surface" onImage={!frosted} onClick={onBack} noTooltip />
        <div className="flex">{actions?.(!frosted)}</div>
      </div>
      {floatingBar && <div className="absolute inset-x-0 bottom-0 z-20">{floatingBar}</div>}
    </div>
  );
}
