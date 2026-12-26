"use client";

import * as React from "react";
import { inputDemos } from "./inputs";
import { contentDemos } from "./content";
import { overlayDemos } from "./overlays";

export const demos: Record<string, () => React.ReactNode> = { ...inputDemos, ...contentDemos, ...overlayDemos };

/** Renders the live demo for `slug:id`. */
export function Demo({ id }: { id: string }) {
  const render = demos[id];
  if (!render) return <p className="text-body-medium text-text-secondary">Preview missing: {id}</p>;
  return <>{render()}</>;
}
