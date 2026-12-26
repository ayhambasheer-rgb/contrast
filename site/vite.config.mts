// The artifact build (npm run build:artifact): the docs as one static
// single-page app with relative paths — see artifact/main.tsx.
import path from "node:path";
import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import tailwindcss from "@tailwindcss/vite";

const here = path.dirname(fileURLToPath(import.meta.url));
const r = (p: string) => path.resolve(here, p);

export default defineConfig({
  root: here,
  base: "./",
  publicDir: false,
  plugins: [tailwindcss()],
  resolve: {
    alias: [
      { find: /^@\/lib\/docs\/guidelines-source$/, replacement: r("artifact/shims/guidelines-source.ts") },
      { find: /^next\/link$/, replacement: r("artifact/shims/next-link.tsx") },
      { find: /^next\/navigation$/, replacement: r("artifact/shims/next-navigation.ts") },
      { find: /^@\//, replacement: r(".") + "/" },
    ],
  },
  define: {
    "process.env.NEXT_PUBLIC_ARTIFACT": JSON.stringify("1"),
    "process.env.NODE_ENV": JSON.stringify("production"),
  },
  oxc: { jsx: { runtime: "automatic" } },
  build: {
    outDir: "out-artifact",
    emptyOutDir: true,
    cssCodeSplit: false,
    sourcemap: false,
    modulePreload: false,
    chunkSizeWarningLimit: 4000,
    rollupOptions: {
      input: r("artifact/main.tsx"),
      onwarn(w, warn) {
        if (w.code === "MODULE_LEVEL_DIRECTIVE") return;
        warn(w);
      },
      output: {
        format: "iife",
        entryFileNames: "app.js",
        assetFileNames: "app[extname]",
      },
    },
  },
});
