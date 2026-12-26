// Artifact build: the guidelines are bundled instead of read from disk.
import md from "../../content/GUIDELINES.md?raw";

export function guidelinesMarkdown() {
  return md;
}
export function flutterBuilt() {
  return true;
}
