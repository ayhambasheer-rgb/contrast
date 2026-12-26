import type { Metadata, Viewport } from "next";
import "./globals.css";
import { SettingsProvider, settingsScript } from "@/components/docs/settings";

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000"),
  title: { default: "Contrast — a monotone design system", template: "%s · Contrast" },
  description:
    "Contrast is a monotone baseline design system for Flutter: black, white and a neutral grey ramp. Components, tokens, patterns and guidelines — previewed live.",
  icons: { icon: "/favicon.svg" },
};

export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#FAFAFA" },
    { media: "(prefers-color-scheme: dark)", color: "#000000" },
  ],
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" dir="ltr" className="light" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: settingsScript }} />
      </head>
      <body className="min-h-dvh">
        <SettingsProvider>{children}</SettingsProvider>
      </body>
    </html>
  );
}
