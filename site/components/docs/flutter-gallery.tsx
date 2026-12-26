"use client";

import * as React from "react";
import { SegmentedControl } from "@/components/contrast";
import { useSettings } from "./settings";
import { ARTIFACT, FLUTTER_INDEX } from "@/lib/site";

const pages = ["Foundations", "Components", "Patterns", "Guidelines"];

/** The real Flutter web gallery (example/), embedded with its own query parameters. */
export function FlutterGallery() {
  const site = useSettings();
  const [page, setPage] = React.useState("1");
  const [device, setDevice] = React.useState("phone");
  const [theme, setTheme] = React.useState<string>(site.theme);
  const [dir, setDir] = React.useState<string>(site.dir);
  const src = `${FLUTTER_INDEX}?page=${page}&theme=${theme}&dir=${dir}`;
  return (
    <div className="flex flex-col gap-lg">
      <div className="flex flex-col gap-md">
        <div className="scrollbar-none -mx-xs overflow-x-auto px-xs"><SegmentedControl label="Gallery page" expand={false} className="min-w-max" value={page} onValueChange={setPage} segments={pages.map((p, i) => ({ value: String(i), label: p }))} /></div>
        <div className="flex flex-wrap gap-sm">
          <SegmentedControl label="Device" expand={false} value={device} onValueChange={setDevice} segments={[{ value: "phone", label: "Phone" }, { value: "desktop", label: "Wide" }]} />
          <SegmentedControl label="Theme" expand={false} value={theme} onValueChange={setTheme} segments={[{ value: "light", label: "Light" }, { value: "dark", label: "Dark" }]} />
          <SegmentedControl label="Direction" expand={false} value={dir} onValueChange={setDir} segments={[{ value: "ltr", label: "LTR" }, { value: "rtl", label: "RTL" }]} />
        </div>
      </div>
      <div className="flex justify-center rounded-card border border-border-subtle bg-surface-muted p-lg">
        <div
          className={device === "phone" ? "overflow-hidden rounded-[44px] border-[10px] border-surface-inverse bg-surface-inverse shadow-floating" : "w-full overflow-hidden rounded-lg border border-border-subtle"}
          style={device === "phone" ? { width: 393 + 20, height: 852 + 20 } : { height: 800 }}
        >
          <iframe key={src} src={src} title={`Contrast Flutter gallery — ${pages[+page]}`} className="size-full border-0 bg-canvas" style={device === "phone" ? { borderRadius: 34 } : undefined} />
        </div>
      </div>
      {!ARTIFACT && (
      <p className="text-body-small text-text-secondary">
        Open it full screen:{" "}
        <a className="underline underline-offset-4" href={src} target="_blank" rel="noreferrer">
          {src}
        </a>
      </p>
      )}
    </div>
  );
}
