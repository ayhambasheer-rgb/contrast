"use client";

import * as React from "react";
import { Direction } from "radix-ui";
import { IconButton } from "@/components/contrast";
import { safeStorage } from "@/lib/site";

export type Theme = "light" | "dark";
export type Dir = "ltr" | "rtl";

/** Runs before paint (in <head>): applies the saved theme and direction. */
export const settingsScript = `(function(){try{var d=document.documentElement;var t=localStorage.getItem('contrast-theme');if(t!=='light'&&t!=='dark'){t=matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light'}d.classList.remove('light','dark');d.classList.add(t);var r=localStorage.getItem('contrast-dir');d.dir=r==='rtl'?'rtl':'ltr';}catch(e){}})();`;

const EVENT = "contrast-settings";

function read(): { theme: Theme; dir: Dir } {
  if (typeof document === "undefined") return { theme: "light", dir: "ltr" };
  const d = document.documentElement;
  return { theme: d.classList.contains("dark") ? "dark" : "light", dir: d.dir === "rtl" ? "rtl" : "ltr" };
}

function subscribe(cb: () => void) {
  window.addEventListener(EVENT, cb);
  window.addEventListener("storage", cb);
  return () => {
    window.removeEventListener(EVENT, cb);
    window.removeEventListener("storage", cb);
  };
}

let cache = { theme: "light" as Theme, dir: "ltr" as Dir };
function snapshot() {
  const next = read();
  if (next.theme !== cache.theme || next.dir !== cache.dir) cache = next;
  return cache;
}
const serverSnapshot = { theme: "light" as Theme, dir: "ltr" as Dir };

/** The site-wide theme and direction (persisted in localStorage). */
export function useSettings() {
  const s = React.useSyncExternalStore(subscribe, snapshot, () => serverSnapshot);
  const setTheme = React.useCallback((t: Theme) => {
    const d = document.documentElement;
    d.classList.remove("light", "dark");
    d.classList.add(t);
    safeStorage.set("contrast-theme", t);
    window.dispatchEvent(new Event(EVENT));
  }, []);
  const setDir = React.useCallback((dir: Dir) => {
    document.documentElement.dir = dir;
    safeStorage.set("contrast-dir", dir);
    window.dispatchEvent(new Event(EVENT));
  }, []);
  return { ...s, setTheme, setDir };
}

export function SettingsProvider({ children }: { children: React.ReactNode }) {
  const { dir } = useSettings();
  return <Direction.Provider dir={dir}>{children}</Direction.Provider>;
}

export function ThemeToggle() {
  const { theme, setTheme } = useSettings();
  const dark = theme === "dark";
  return (
    <IconButton
      icon={dark ? "lightMode" : "darkMode"}
      semanticLabel={dark ? "Switch to light theme" : "Switch to dark theme"}
      variant="surface"
      onClick={() => setTheme(dark ? "light" : "dark")}
    />
  );
}

export function DirToggle() {
  const { dir, setDir } = useSettings();
  return (
    <IconButton
      icon="textDirection"
      semanticLabel={dir === "rtl" ? "Switch to left-to-right" : "Switch to right-to-left"}
      selected={dir === "rtl"}
      selectedIcon="textDirection"
      variant="surface"
      onClick={() => setDir(dir === "rtl" ? "ltr" : "rtl")}
    />
  );
}
