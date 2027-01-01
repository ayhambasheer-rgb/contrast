// The page's side of the local Studio server (lib/src/studio/server.dart).

export type Theme = "light" | "dark";

export interface Github {
  target: "existing" | "new" | "local";
  repo: string;
  visibility: "private" | "public";
  branch: string;
  pullRequest: boolean;
  checks: boolean;
}

export interface Brand {
  name: string;
  accent: string | null;
  accentDark: string | null;
  accentUse: "moments" | "action";
  neutral: "pure" | "warm" | "cool";
  font: string;
  arabicFont: string;
  logo: string;
  logoOnDark: "same" | "tint" | "tile";
  github: Github;
}

export interface Resolved {
  light: Record<string, string>;
  dark: Record<string, string>;
  accentLight: string | null;
  onAccentLight: string | null;
  accentDark: string | null;
  onAccentDark: string | null;
  checks: { name: string; ratio: number; minimum: number; passes: boolean }[];
  notes: string[];
}

export interface Progress {
  text: string;
  state: "doing" | "done" | "failed";
  url?: string;
}

export interface State {
  brand: Brand;
  resolved: Resolved;
  slug: string;
  submitted: boolean;
  finished: boolean;
  progress: Progress[];
}

export interface Found {
  names: string[];
  colors: { hex: string; source: string }[];
  fonts: string[];
  logos: string[];
}

export interface Project {
  folder: string;
  git: boolean;
  repo: string | null;
  branch: string | null;
  changes: number;
  gh: boolean;
}

// The token arrives after the #, which browsers never send anywhere. Keep it
// for reloads and take it out of the address.
const token = (() => {
  const m = location.hash.match(/t=([0-9a-f]+)/);
  if (m) {
    sessionStorage.setItem("studio-token", m[1]);
    history.replaceState(null, "", location.pathname);
    return m[1];
  }
  return sessionStorage.getItem("studio-token") ?? "";
})();

export const hasToken = token !== "";

export async function api<T>(path: string, body?: unknown): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`/api/${path}`, {
      method: body === undefined ? "GET" : "POST",
      headers: { "x-studio-token": token, ...(body === undefined ? {} : { "content-type": "application/json" }) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch {
    throw new Error("Contrast Studio has closed. Start it again from Claude Code.");
  }
  const json = await res.json();
  if (!res.ok) throw new Error(json.error ?? "Something went wrong.");
  return json as T;
}

export function listen(onState: (s: State) => void, onOpen: (open: boolean) => void) {
  const es = new EventSource(`/api/events?t=${token}`);
  es.onmessage = (e) => onState(JSON.parse(e.data));
  es.onopen = () => onOpen(true);
  es.onerror = () => onOpen(false);
  return () => es.close();
}

export const logoUrl = (version: number) => `/api/logo?t=${token}&v=${version}`;
