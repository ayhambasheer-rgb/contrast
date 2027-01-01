export const GITHUB = "https://github.com/ayhambasheer-rgb/contrast";
/** Where this site is live. It also serves the shadcn registry, under /r. */
export const SITE = "https://contrast-design-system.vercel.app";
export const VERSION = "2.2.0";
/** The newest version with a tag on GitHub: what the install instructions pin. */
export const RELEASED = "2.2.0";
export const REPO = "ayhambasheer-rgb/contrast";

/** True in the single-page artifact build (relative paths, hash routes). */
export const ARTIFACT = process.env.NEXT_PUBLIC_ARTIFACT === "1";
/** Where the embedded Flutter gallery lives. */
// The folder, not the file: some hosts (Vercel) answer 404 for index.html
// itself. `next dev` is the other way round and serves only the file.
export const FLUTTER_INDEX = ARTIFACT ? "flutter/index.html" : process.env.NODE_ENV === "development" ? "/flutter/index.html" : "/flutter/";

/** localStorage that never throws (sandboxed iframes may block it). */
export const safeStorage = {
  get(k: string) {
    try {
      return window.localStorage.getItem(k);
    } catch {
      return null;
    }
  },
  set(k: string, v: string) {
    try {
      window.localStorage.setItem(k, v);
    } catch {
      /* storage unavailable */
    }
  },
};

/** Clipboard write that never throws; call from a click handler. */
export function copyText(text: string): Promise<boolean> {
  try {
    if (!navigator.clipboard?.writeText) return Promise.resolve(false);
    return navigator.clipboard.writeText(text).then(
      () => true,
      () => false,
    );
  } catch {
    return Promise.resolve(false);
  }
}
