// The Contrast Studio page (npm run build:studio): one small page that the
// Dart server in lib/src/studio serves on the person's own computer.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import tailwindcss from "@tailwindcss/vite";

const here = path.dirname(fileURLToPath(import.meta.url));
const out = path.resolve(here, "../lib/src/studio/web");

export default defineConfig({
  root: here,
  base: "./",
  publicDir: false,
  plugins: [
    tailwindcss(),
    {
      name: "studio-page",
      closeBundle() {
        fs.copyFileSync(path.join(here, "public/favicon.svg"), path.join(out, "favicon.svg"));
        fs.writeFileSync(
          path.join(out, "index.html"),
          `<!doctype html>
<html lang="en" dir="ltr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Contrast Studio</title>
<link rel="icon" href="/favicon.svg">
<link rel="stylesheet" href="/app.css">
<script defer src="/app.js"></script>
</head>
<body>
<div id="root"></div>
<noscript>Contrast Studio needs JavaScript.</noscript>
</body>
</html>
`,
        );
      },
    },
  ],
  resolve: { alias: [{ find: /^@\//, replacement: `${here}/` }] },
  define: { "process.env.NEXT_PUBLIC_ARTIFACT": JSON.stringify("1"), "process.env.NODE_ENV": JSON.stringify("production") },
  oxc: { jsx: { runtime: "automatic" } },
  build: {
    outDir: out,
    emptyOutDir: true,
    cssCodeSplit: false,
    sourcemap: false,
    modulePreload: false,
    chunkSizeWarningLimit: 4000,
    rollupOptions: {
      input: path.resolve(here, "studio/main.tsx"),
      onwarn(w, warn) {
        if (w.code !== "MODULE_LEVEL_DIRECTIVE") warn(w);
      },
      output: { format: "iife", entryFileNames: "app.js", assetFileNames: "app[extname]" },
    },
  },
});
