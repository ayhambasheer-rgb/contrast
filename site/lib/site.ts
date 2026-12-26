export const GITHUB = "https://github.com/ayhambasheer-rgb/contrast";
export const VERSION = "1.2.1";
export const REPO = "ayhambasheer-rgb/contrast";

/** True in the single-page artifact build (relative paths, hash routes). */
export const ARTIFACT = process.env.NEXT_PUBLIC_ARTIFACT === "1";
/** Where the embedded Flutter gallery lives. */
export const FLUTTER_INDEX = ARTIFACT ? "flutter/index.html" : "/flutter/index.html";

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
