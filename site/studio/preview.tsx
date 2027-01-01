import * as React from "react";
import {
  BottomNav,
  Button,
  Card,
  Chip,
  IconButton,
  Price,
  Rating,
  SectionHeader,
  SegmentedControl,
  TopBarHome,
  Notice,
  TextField,
  OptionTile,
  Switch,
  Tag,
  QuantityStepper,
} from "@/components/contrast";
import { PhoneScreen } from "@/components/patterns/phone-frame";
import { screens } from "@/components/patterns/screens";
import { logoUrl, type Brand, type Resolved, type State, type Theme } from "./api";

const kebab = (s: string) => s.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`);

/** The brand as CSS: the roles that differ, the brand colour and the fonts. */
export function brandStyle(b: Brand, r: Resolved, theme: Theme): React.CSSProperties {
  const v: Record<string, string> = {};
  for (const [k, hex] of Object.entries(r[theme])) if (k !== "scrim" && k !== "shadow") v[`--${kebab(k)}`] = hex;
  const dark = theme === "dark";
  v["--brand"] = (dark ? r.accentDark : r.accentLight) ?? r[theme].surfaceInverse;
  v["--on-brand"] = (dark ? r.onAccentDark : r.onAccentLight) ?? r[theme].onSurfaceInverse;
  const family = [b.font, b.arabicFont].filter(Boolean).map((f) => `"${f}"`);
  if (family.length) v.fontFamily = [...family, "system-ui", "sans-serif"].join(", ");
  return v as React.CSSProperties;
}

/** Loads the chosen Google Fonts for the preview. */
export function useFonts(families: string[]) {
  const key = families.filter(Boolean).join("|");
  React.useEffect(() => {
    if (!key) return;
    const links = key.split("|").map((f) => {
      const id = `font-${f.replace(/\W/g, "-")}`;
      if (document.getElementById(id)) return null;
      const l = document.createElement("link");
      l.id = id;
      l.rel = "stylesheet";
      l.href = `https://fonts.googleapis.com/css2?family=${encodeURIComponent(f)}:wght@400;500;600;700&display=swap`;
      document.head.append(l);
      return l;
    });
    void links;
  }, [key]);
}

export function Logo({ brand, theme, height, version }: { brand: Brand; theme: Theme; height: number; version: number }) {
  if (!brand.logo) return <span className="truncate text-title-large font-bold">{brand.name}</span>;
  const img = (
    // eslint-disable-next-line @next/next/no-img-element -- a local file, outside Next
    <img
      src={logoUrl(version)}
      alt={brand.name}
      style={{ height, width: "auto", maxWidth: 220, objectFit: "contain", filter: theme === "dark" && brand.logoOnDark === "tint" ? "brightness(0) invert(1)" : undefined }}
    />
  );
  return theme === "dark" && brand.logoOnDark === "tile" ? <span className="inline-flex rounded-md bg-[#fff] p-xs">{img}</span> : img;
}

const words = {
  en: {
    tabs: ["Home", "Search", "Cart", "Account"],
    hero: ["New season", "A brand moment: your colour, with text that stays readable."],
    cta: "Shop now",
    chips: ["All", "Shirts", "Bags", "Shoes"],
    more: ["New arrivals", "See all"],
    items: ["Linen overshirt", "Canvas tote"],
    add: "Add to cart",
  },
  ar: {
    tabs: ["الرئيسية", "البحث", "السلة", "الحساب"],
    hero: ["موسم جديد", "لحظة للعلامة: لونك، مع نص يبقى سهل القراءة."],
    cta: "تسوّق الآن",
    chips: ["الكل", "قمصان", "حقائب", "أحذية"],
    more: ["وصل حديثًا", "عرض الكل"],
    items: ["قميص كتان", "حقيبة قماش"],
    add: "أضف إلى السلة",
  },
};

const pattern = "repeating-linear-gradient(135deg, transparent 0 14px, color-mix(in srgb, currentColor 9%, transparent) 14px 15px)";

function Home({ brand, theme, rtl, version }: { brand: Brand; theme: Theme; rtl: boolean; version: number }) {
  const w = words[rtl ? "ar" : "en"];
  const [tab, setTab] = React.useState(0);
  const [chip, setChip] = React.useState(0);
  return (
    <>
      <TopBarHome mark={<Logo brand={brand} theme={theme} height={28} version={version} />} />
      <div className="scrollbar-none min-h-0 flex-1 overflow-y-auto px-lg pb-[112px]">
        <div className="flex min-h-[190px] flex-col items-start justify-end gap-xs rounded-card bg-[var(--brand)] p-xl text-[var(--on-brand)]" style={{ backgroundImage: pattern }}>
          <p className="text-headline-small">{w.hero[0]}</p>
          <p className="text-body-medium">{w.hero[1]}</p>
        </div>
        <Button label={w.cta} expand className="mt-lg" />
        <div className="mt-lg flex gap-sm overflow-x-auto scrollbar-none">
          {w.chips.map((c, i) => (
            <Chip key={c} label={c} kind="choice" selected={i === chip} onSelectedChange={() => setChip(i)} />
          ))}
        </div>
        <SectionHeader title={w.more[0]} actionLabel={w.more[1]} onAction={() => {}} className="mt-lg" />
        <div className="mt-xs grid grid-cols-2 gap-md">
          {w.items.map((n, i) => (
            <Card key={n} padding="md" media={<div className="h-[104px] bg-surface-selected text-text-secondary" style={{ backgroundImage: pattern }} />} onClick={() => {}} semanticLabel={n}>
              <p className="truncate text-title-small">{n}</p>
              <div className="mt-xxs flex flex-col items-start gap-xxs">
                <Price amount={["49.00", "19.00"][i]} />
                <Rating value={4.6} />
              </div>
            </Card>
          ))}
        </div>
      </div>
      <BottomNav
        destinations={w.tabs.map((label, i) => ({ label, icon: (["home", "search", "cart", "person"] as const)[i], badgeCount: i === 2 ? 2 : undefined }))}
        value={tab}
        onValueChange={setTab}
        className="absolute inset-x-0 bottom-0 z-20"
      />
    </>
  );
}

function Parts() {
  const [range, setRange] = React.useState("week");
  const [speed, setSpeed] = React.useState("standard");
  const [stock, setStock] = React.useState(true);
  const [on, setOn] = React.useState(true);
  const [q, setQ] = React.useState(2);
  return (
    <div className="scrollbar-none flex min-h-0 flex-1 flex-col gap-lg overflow-y-auto px-lg pt-md pb-xxl">
      <Button label="Main action" expand />
      <div className="flex flex-wrap items-center gap-sm">
        <Button label="Secondary" variant="secondary" />
        <Button label="Delete" variant="destructive" />
        <IconButton icon="share" semanticLabel="Share" variant="surface" noTooltip />
      </div>
      <SegmentedControl label="Range" value={range} onValueChange={setRange} segments={[{ value: "day", label: "Day" }, { value: "week", label: "Week" }, { value: "month", label: "Month" }]} />
      <div className="flex flex-wrap items-center gap-sm">
        <Chip label="In stock" selected={stock} onSelectedChange={setStock} />
        <Chip label="On sale" />
        <Tag label="Delivered" status="success" />
      </div>
      <TextField label="Email" prefixIcon="mail" helper="We send the receipt here." />
      <div role="radiogroup" aria-label="Delivery" className="flex flex-col gap-sm">
        <OptionTile title="Standard" trailing={<Price amount="Free" />} selected={speed === "standard"} onSelect={() => setSpeed("standard")} />
        <OptionTile title="Express" trailing={<Price amount="9.00" />} selected={speed === "express"} onSelect={() => setSpeed("express")} />
      </div>
      <div className="flex items-center justify-between">
        <span className="text-body-large">Quantity</span>
        <QuantityStepper value={q} onValueChange={setQ} min={1} semanticLabel="Quantity" />
      </div>
      <Switch label="Order updates" checked={on} onCheckedChange={setOn} />
      <Notice status="error" title="Payment failed" message="Status never uses the brand colour, so everyone can read it." />
    </div>
  );
}

function Board({ brand, resolved, theme, version }: { brand: Brand; resolved: Resolved; theme: Theme; version: number }) {
  const hex = theme === "dark" ? resolved.accentDark : resolved.accentLight;
  return (
    <div className="scrollbar-none flex min-h-0 flex-1 flex-col gap-md overflow-y-auto px-lg pt-md pb-xxl">
      <div className="flex h-[150px] items-center justify-center rounded-card border border-border-subtle bg-surface">
        <Logo brand={brand} theme={theme} height={56} version={version} />
      </div>
      <div className="flex min-h-[150px] flex-col justify-end rounded-card bg-[var(--brand)] p-lg text-[var(--on-brand)]">
        <p className="text-title-large">{brand.name}</p>
        <p className="tabular text-body-medium">{hex ?? "No brand colour: black and white"}</p>
      </div>
      <div className="grid grid-cols-5 overflow-hidden rounded-card border border-border-subtle">
        {(["canvas", "surface", "surfaceMuted", "surfaceSelected", "textPrimary"] as const).map((r) => (
          <span key={r} className="h-[56px]" style={{ background: `var(--${kebab(r)})` }} title={`${r} ${resolved[theme][r]}`} />
        ))}
      </div>
      <p className="mt-sm text-headline-medium">Headline</p>
      <p className="text-title-medium">The title of a card</p>
      <p className="text-body-large">Body text stays easy to read at every size.</p>
      <p dir="rtl" lang="ar" className="text-title-medium">عنوان البطاقة بالعربية</p>
      <p dir="rtl" lang="ar" className="text-body-large">النص يبقى واضحًا وسهل القراءة بكل الأحجام.</p>
    </div>
  );
}

export const previews = [
  { value: "home", label: "Home" },
  { value: "brand", label: "Brand" },
  { value: "parts", label: "Components" },
  { value: "detail", label: "Product" },
  { value: "checkout", label: "Checkout" },
  { value: "chat", label: "Chat" },
] as const;
export type PreviewId = (typeof previews)[number]["value"];

/** One phone in the brand, scaled to fit. */
export function BrandPhone({ state, screen, theme, rtl, scale, version }: { state: State; screen: PreviewId; theme: Theme; rtl: boolean; scale: number; version: number }) {
  const { brand, resolved } = state;
  const content = () => {
    switch (screen) {
      case "home":
        return <Home brand={brand} theme={theme} rtl={rtl} version={version} />;
      case "brand":
        return <Board brand={brand} resolved={resolved} theme={theme} version={version} />;
      case "parts":
        return <Parts />;
      default:
        return screens[screen]();
    }
  };
  return (
    <figure className="flex flex-col items-center gap-sm">
      <div>
        <div style={{ zoom: scale }}>
          <PhoneScreen theme={theme} dir={rtl ? "rtl" : "ltr"} label={`${brand.name}, ${screen}, ${theme}`} style={brandStyle(brand, resolved, theme)}>
            <React.Fragment key={screen}>{content()}</React.Fragment>
          </PhoneScreen>
        </div>
      </div>
      <figcaption className="text-label-medium text-text-secondary">{theme === "light" ? "Light" : "Dark"}</figcaption>
    </figure>
  );
}
