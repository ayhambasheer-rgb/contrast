// Artifact build: next/navigation backed by the location hash.
import * as React from "react";
import { hashToPath, pathToHash } from "../routes";

function subscribe(cb: () => void) {
  window.addEventListener("hashchange", cb);
  return () => window.removeEventListener("hashchange", cb);
}
const read = () => hashToPath(window.location.hash);

export function usePathname() {
  return React.useSyncExternalStore(subscribe, read, () => "/");
}

export function navigate(href: string) {
  const h = pathToHash(href);
  if (window.location.hash === h) window.scrollTo(0, 0);
  else window.location.hash = h;
}

export function useRouter() {
  return { push: navigate, replace: navigate, back: () => history.back(), forward: () => history.forward(), refresh: () => {}, prefetch: () => {} };
}

export class NotFoundError extends Error {}
export function notFound(): never {
  throw new NotFoundError("Not found");
}
