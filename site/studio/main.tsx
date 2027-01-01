// Contrast Studio: the wizard that `dart run contrast:studio` serves on the
// person's own computer. Built by `npm run build:studio` into
// lib/src/studio/web.
import * as React from "react";
import { createRoot } from "react-dom/client";
import "../app/globals.css";
import {
  Button,
  Card,
  Chip,
  ChipGroup,
  ContrastLogo,
  FieldError,
  Icon,
  IconButton,
  Notice,
  OptionTile,
  SegmentedControl,
  Spinner,
  StepIndicator,
  Switch,
  TextField,
} from "@/components/contrast";
import { cn } from "@/lib/utils";
import { api, hasToken, listen, logoUrl, type Brand, type Found, type Github, type Project, type State } from "./api";
import { readLogo, toBlob } from "./image";
import { BrandPhone, previews, useFonts, type PreviewId } from "./preview";

const steps = ["Brand", "Colour", "Type", "Project"];
const latin = ["Inter", "Manrope", "Poppins", "Plus Jakarta Sans", "DM Sans", "IBM Plex Sans", "Work Sans", "Space Grotesk"];
const arabic = ["Cairo", "Tajawal", "IBM Plex Sans Arabic", "Noto Sans Arabic", "Almarai", "Readex Pro"];

type Patch = Partial<Omit<Brand, "github">> & { github?: Partial<Github> };

function Heading({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div>
      <h1 className="text-headline-small">{title}</h1>
      <p className="mt-xs text-body-medium text-text-secondary">{children}</p>
    </div>
  );
}

const Label = ({ children }: { children: React.ReactNode }) => <h2 className="text-title-small">{children}</h2>;

/* ── 1. Brand ─────────────────────────────────────────────────────────── */

function BrandStep({ state, set, found, setFound, version, bump }: { state: State; set: (p: Patch) => void; found: Found | null; setFound: (f: Found) => void; version: number; bump: () => void }) {
  const { brand } = state;
  const [url, setUrl] = React.useState("");
  const [busy, setBusy] = React.useState<string | null>(null);
  const [error, setError] = React.useState<string | null>(null);
  const [over, setOver] = React.useState(false);
  const file = React.useRef<HTMLInputElement>(null);

  const run = async (what: string, job: () => Promise<void>) => {
    setBusy(what);
    setError(null);
    try {
      await job();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(null);
    }
  };

  const takeLogo = async (blob: Blob, before: Found | null, hasColour: boolean) => {
    const l = await readLogo(blob);
    await api("logo", { png: l.png, svg: l.svg, onDark: l.onDark });
    bump();
    const old = before ?? { names: [], colors: [], fonts: [], logos: [] };
    const colors = [...l.colors.map((hex) => ({ hex, source: "the logo" })), ...old.colors].filter((c, i, all) => all.findIndex((x) => x.hex === c.hex) === i);
    setFound({ ...old, colors });
    if (l.colors[0] && !hasColour) set({ accent: l.colors[0] });
  };

  const extract = (from: "project" | "website") =>
    run(from, async () => {
      const f = await api<Found>("extract", from === "project" ? { from } : { from, url });
      setFound(f);
      const patch: Patch = {};
      if (f.names[0] && brand.name === "My product") patch.name = f.names[0];
      if (f.colors[0]) patch.accent = f.colors[0].hex;
      set(patch);
      if (!f.colors.length && !f.logos.length && !f.fonts.length) throw new Error("No brand found here yet. Upload a logo or read a website.");
      // The first image that can be read is the logo; the rest stay a choice.
      for (const from of f.logos.slice(0, 3)) {
        try {
          await takeLogo(toBlob(await api("image", { from })), f, !!f.colors.length || !!brand.accent);
          break;
        } catch {
          continue;
        }
      }
    });

  const pick = (f?: File) => f && run("logo", () => takeLogo(f, found, !!brand.accent));

  return (
    <>
      <Heading title="Start with your brand">Read it from a logo, a website or this project. Everything can be changed later, and your files stay on this computer.</Heading>
      <TextField label="Product name" value={brand.name} onChange={(e) => set({ name: e.target.value })} maxLength={60} />

      <div className="flex flex-col gap-sm">
        <Label>Logo</Label>
        <input ref={file} type="file" accept="image/png,image/svg+xml,image/jpeg,image/webp" className="sr-only" tabIndex={-1} aria-hidden onChange={(e) => { pick(e.target.files?.[0]); e.target.value = ""; }} />
        <button
          type="button"
          onClick={() => file.current?.click()}
          onDragOver={(e) => { e.preventDefault(); setOver(true); }}
          onDragLeave={() => setOver(false)}
          onDrop={(e) => { e.preventDefault(); setOver(false); pick(e.dataTransfer.files[0]); }}
          className={cn("state-layer flex min-h-[112px] w-full flex-col items-center justify-center gap-sm rounded-card border border-dashed bg-surface p-lg text-center", over ? "border-border-selected bg-surface-selected" : "border-border-strong")}
        >
          {busy === "logo" ? (
            <Spinner semanticLabel="Reading the logo" />
          ) : brand.logo ? (
            <>
              {/* eslint-disable-next-line @next/next/no-img-element -- a local file, outside Next */}
              <img src={logoUrl(version)} alt={`${brand.name} logo`} className="max-h-[56px] max-w-[220px] object-contain" />
              <span className="text-body-small text-text-secondary">Drop or choose another</span>
            </>
          ) : (
            <>
              <Icon name="upload" />
              <span className="text-label-large">Drop a logo, or choose a file</span>
              <span className="text-body-small text-text-secondary">SVG or PNG, 8 MB at most</span>
            </>
          )}
        </button>
      </div>

      {brand.logo && (
        <div className="flex flex-col gap-sm">
          <Label>On a dark page, the logo</Label>
          <SegmentedControl
            label="Logo on dark"
            value={brand.logoOnDark}
            onValueChange={(v) => set({ logoOnDark: v })}
            segments={[{ value: "same", label: "Stays" }, { value: "tint", label: "Turns white" }, { value: "tile", label: "Gets a tile" }]}
          />
        </div>
      )}

      <form className="flex flex-col gap-sm" onSubmit={(e) => { e.preventDefault(); if (url.trim()) extract("website"); }}>
        <Label>Or read it from</Label>
        <div className="flex items-start gap-sm">
          <TextField label="Your website" placeholder="example.com" inputMode="url" value={url} onChange={(e) => setUrl(e.target.value)} className="min-w-0 flex-1" />
          <Button type="submit" label="Read" variant="secondary" className="mt-xs" loading={busy === "website"} disabled={!url.trim() || !!busy} />
        </div>
        <Button label="Read this project" icon="search" variant="secondary" expand loading={busy === "project"} disabled={!!busy} onClick={() => extract("project")} />
      </form>
      {error && <FieldError message={error} />}
      {found && !error && (
        <p role="status" className="flex items-center gap-sm text-body-medium">
          <Icon name="success" size={20} />
          {[found.colors.length && `${found.colors.length} ${found.colors.length === 1 ? "colour" : "colours"}`, found.fonts.length && `${found.fonts.length} ${found.fonts.length === 1 ? "font" : "fonts"}`, brand.logo && "a logo"].filter(Boolean).join(", ") || "Nothing new"} found
        </p>
      )}
    </>
  );
}

/* ── 2. Colour ────────────────────────────────────────────────────────── */

function Swatch({ hex, on, onClick, title }: { hex: string; on: boolean; onClick: () => void; title: string }) {
  return (
    <button
      type="button"
      role="radio"
      aria-checked={on}
      aria-label={`${hex}, from ${title}`}
      title={`${hex}, from ${title}`}
      onClick={onClick}
      className={cn("flex size-[48px] items-center justify-center rounded-full border-[1.5px]", on ? "border-border-selected" : "border-transparent")}
    >
      <span className="size-[36px] rounded-full border border-border-control" style={{ background: hex }} />
    </button>
  );
}

function ColourStep({ state, set, found }: { state: State; set: (p: Patch) => void; found: Found | null }) {
  const { brand, resolved } = state;
  const [hex, setHex] = React.useState(brand.accent ?? "");
  const [seen, setSeen] = React.useState(brand.accent);
  // Follow changes that come from elsewhere (a swatch, Claude).
  if (seen !== brand.accent) {
    setSeen(brand.accent);
    setHex(brand.accent ?? "");
  }
  const valid = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i.test(hex.trim());
  const list = [...(found?.colors ?? [])];
  if (brand.accent && !list.some((c) => c.hex === brand.accent)) list.unshift({ hex: brand.accent, source: "your choice" });
  const failing = resolved.checks.filter((c) => !c.passes);
  const text = resolved.checks.filter((c) => c.minimum === 4.5);
  return (
    <>
      <Heading title="Your colour, used with care">The system stays black, white and grey, so your colour stands out where it counts.</Heading>
      <div className="flex flex-col gap-sm">
        <Label>Brand colour</Label>
        {list.length > 0 && (
          <div role="radiogroup" aria-label="Brand colour" className="-ms-[6px] flex flex-wrap gap-xs">
            {list.slice(0, 8).map((c) => (
              <Swatch key={c.hex} hex={c.hex} title={c.source} on={c.hex === brand.accent} onClick={() => set({ accent: c.hex })} />
            ))}
          </div>
        )}
        <div className="flex items-start gap-sm">
          <TextField
            label="Hex code"
            value={hex}
            className="min-w-0 flex-1"
            error={hex && !valid ? "Use a code like #0A7C66." : undefined}
            onChange={(e) => {
              setHex(e.target.value);
              const v = e.target.value.trim().replace(/^#?/, "#");
              if (/^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(v)) {
                const full = (v.length === 4 ? `#${[...v.slice(1)].map((c) => c + c).join("")}` : v).toUpperCase();
                setSeen(full);
                set({ accent: full });
              }
            }}
          />
          <input type="color" aria-label="Pick a colour" value={brand.accent?.toLowerCase() ?? "#000000"} onChange={(e) => set({ accent: e.target.value.toUpperCase() })} className="h-[56px] w-[56px] cursor-pointer rounded-field border border-border-control bg-surface p-xs" />
        </div>
        {brand.accent && <Button label="No brand colour" variant="tertiary" className="self-start" onClick={() => set({ accent: null })} />}
      </div>

      <div className="flex flex-col gap-sm" role="radiogroup" aria-label="Where it appears">
        <Label>Where it appears</Label>
        <OptionTile title="Brand moments" subtitle="The logo, one hero, an illustration" selected={brand.accentUse === "moments"} onSelect={() => set({ accentUse: "moments" })} />
        <OptionTile title="Brand moments and the main button" subtitle="The one primary action of each screen" selected={brand.accentUse === "action"} disabled={!brand.accent} onSelect={() => set({ accentUse: "action" })} />
      </div>

      <div className="flex flex-col gap-sm">
        <Label>Greys</Label>
        <SegmentedControl label="Greys" value={brand.neutral} onValueChange={(v) => set({ neutral: v })} segments={[{ value: "pure", label: "Neutral" }, { value: "warm", label: "Warm" }, { value: "cool", label: "Cool" }]} />
      </div>

      {resolved.notes.map((n) => (
        <Notice key={n} status="info" message={n} />
      ))}
      <Notice
        status={failing.length ? "warning" : "success"}
        message={
          failing.length
            ? `${failing.length} of ${resolved.checks.length} colour pairs are hard to read: ${failing[0].name}.`
            : `All ${resolved.checks.length} colour pairs are easy to read. The lowest text contrast is ${Math.min(...text.map((c) => c.ratio)).toFixed(1)}:1; 4.5:1 is the minimum.`
        }
      />
    </>
  );
}

/* ── 3. Type ──────────────────────────────────────────────────────────── */

function FontPicker({ title, note, value, options, onPick }: { title: string; note?: string; value: string; options: string[]; onPick: (f: string) => void }) {
  const all = [...new Set([...(value ? [value] : []), ...options])];
  const [other, setOther] = React.useState("");
  return (
    <div className="flex flex-col gap-sm">
      <Label>{title}</Label>
      {note && <p className="-mt-xs text-body-small text-text-secondary">{note}</p>}
      <ChipGroup label={title}>
        <Chip label="System font" kind="choice" selected={!value} onSelectedChange={() => onPick("")} />
        {all.map((f) => (
          <span key={f} style={{ fontFamily: `"${f}", system-ui` }}>
            <Chip label={f} kind="choice" selected={f === value} onSelectedChange={() => onPick(f)} />
          </span>
        ))}
      </ChipGroup>
      <form className="flex items-start gap-sm" onSubmit={(e) => { e.preventDefault(); if (other.trim()) { onPick(other.trim()); setOther(""); } }}>
        <TextField label="Another Google font" value={other} onChange={(e) => setOther(e.target.value)} className="min-w-0 flex-1" />
        <Button type="submit" label="Use" variant="secondary" className="mt-xs" disabled={!other.trim()} />
      </form>
    </div>
  );
}

function TypeStep({ state, set, found }: { state: State; set: (p: Patch) => void; found: Found | null }) {
  const fromBrand = (found?.fonts ?? []).filter((f) => !arabic.includes(f));
  useFonts([...latin, ...arabic]);
  return (
    <>
      <Heading title="The voice of your text">Sizes and weights stay Contrast’s, so screens keep their order. The font is yours.</Heading>
      <FontPicker title="Font" value={state.brand.font} options={[...fromBrand, ...latin]} onPick={(font) => set({ font })} />
      <FontPicker title="Arabic font" note="For Arabic text. With the system font above, it also draws Latin text." value={state.brand.arabicFont} options={arabic} onPick={(arabicFont) => set({ arabicFont })} />
      <Notice status="info" message="Fonts come from Google Fonts. Generating downloads them into your project, so the app does not need the network." />
    </>
  );
}

/* ── 4. Project ───────────────────────────────────────────────────────── */

function ProjectStep({ state, set, project }: { state: State; set: (p: Patch) => void; project: Project | null }) {
  const g = state.brand.github;
  const gh = (github: Partial<Github>) => set({ github });
  const online = g.target !== "local";
  return (
    <>
      <Heading title="Where it goes">The design system is tested on its own branch. Your main branch is not touched.</Heading>
      <div role="radiogroup" aria-label="Where it goes" className="flex flex-col gap-sm">
        {project?.repo && <OptionTile icon="link" title="This GitHub project" subtitle={project.repo} selected={g.target === "existing"} onSelect={() => gh({ target: "existing" })} />}
        {!project?.repo && <OptionTile icon="add" title="A new GitHub project" subtitle={project?.gh === false ? "Needs the GitHub command line (gh)" : "Claude creates it for you"} selected={g.target === "new"} onSelect={() => gh({ target: "new", repo: g.repo || state.slug })} />}
        <OptionTile icon="lock" title="Only this computer" subtitle="A local branch, nothing is uploaded" selected={g.target === "local"} onSelect={() => gh({ target: "local" })} />
      </div>
      {g.target === "new" && (
        <>
          <TextField label="Project name on GitHub" value={g.repo} onChange={(e) => gh({ repo: e.target.value.replace(/\s+/g, "-") })} helper="Or owner/name for an organisation." />
          <div className="flex flex-col gap-sm">
            <Label>Who can see it</Label>
            <SegmentedControl label="Who can see it" value={g.visibility} onValueChange={(visibility) => gh({ visibility })} segments={[{ value: "private", label: "Only you" }, { value: "public", label: "Everyone" }]} />
          </div>
        </>
      )}
      <TextField label="Test branch" value={g.branch} onChange={(e) => gh({ branch: e.target.value.replace(/\s+/g, "-") })} error={g.branch.trim() ? undefined : "Give the branch a name."} />
      {online && (
        <Card padding="none">
          <div className="px-lg py-sm">
            <Switch label="Open a draft pull request" description="A place to review it. Claude never merges it." checked={g.pullRequest} onCheckedChange={(pullRequest) => gh({ pullRequest })} />
            <Switch label="Check it on GitHub" description="Readability, tests and a web preview on every change" checked={g.checks} onCheckedChange={(checks) => gh({ checks })} />
          </div>
        </Card>
      )}
      {!!project?.changes && <Notice status="warning" message={`You have ${project.changes} unsaved ${project.changes === 1 ? "change" : "changes"} in git. Claude keeps them out of the design system’s commit.`} />}
    </>
  );
}

/* ── Done ─────────────────────────────────────────────────────────────── */

function Building({ state, onEdit }: { state: State; onEdit: () => void }) {
  const p = state.progress;
  const failed = p.some((x) => x.state === "failed");
  const [title, text] = state.finished
    ? ["Your design system is ready", "Run it as a real app on your computer, or keep changing it here."]
    : failed
      ? ["Claude needs you", "Something stopped it. Claude Code says what it needs."]
      : ["Claude is building it", "Go back to Claude Code to follow along or answer a question. Each step appears here too."];
  return (
    <>
      <Heading title={title}>{text}</Heading>
      {state.finished && (
        <div className="flex flex-col gap-sm">
          <Label>See it on your computer</Label>
          <code className="select-all overflow-x-auto rounded-container border border-border-subtle bg-surface p-md font-mono text-body-small">flutter run -t lib/design_system/preview.dart</code>
        </div>
      )}
      <ol className="flex flex-col gap-md" aria-live="polite">
        {p.length === 0 && !state.finished && (
          <li className="flex items-center gap-md text-body-large">
            <Spinner size={20} /> Waiting for Claude Code
          </li>
        )}
        {p.map((x) => (
          <li key={x.text} className="flex items-start gap-md text-body-large">
            <span className="mt-[2px]">{x.state === "doing" ? <Spinner size={20} semanticLabel="Under way" /> : <Icon name={x.state === "done" ? "success" : "error"} size={20} label={x.state === "done" ? "Done" : "Failed"} />}</span>
            {x.url ? (
              <a href={x.url} target="_blank" rel="noreferrer" className="underline underline-offset-4">
                {x.text}
              </a>
            ) : (
              <span className={x.state === "failed" ? "font-bold" : undefined}>{x.text}</span>
            )}
          </li>
        ))}
      </ol>
      <Button label="Change something" variant="secondary" className="self-start" onClick={onEdit} />
    </>
  );
}

/* ── Shell ────────────────────────────────────────────────────────────── */

/** The phones, as large as the window allows: both themes when they fit. */
function Stage({ state, version }: { state: State; version: number }) {
  const ref = React.useRef<HTMLDivElement>(null);
  const [fit, setFit] = React.useState({ scale: 0.7, two: true });
  const [screen, setScreen] = React.useState<PreviewId>("home");
  const [rtl, setRtl] = React.useState(false);
  const [theme, setTheme] = React.useState<"light" | "dark">("light");
  React.useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const o = new ResizeObserver(([e]) => {
      const { width, height } = e.contentRect;
      const tall = Math.min(1, (height - 36) / 872);
      const two = width >= 413 * tall * 2 + 24 || width >= 640;
      setFit({ two, scale: Math.max(0.4, Math.min(tall, (width - (two ? 32 : 0)) / (two ? 826 : 413))) });
    });
    o.observe(el);
    return () => o.disconnect();
  }, []);
  return (
    <section aria-label="Preview" className="flex min-h-[720px] min-w-0 flex-col gap-lg p-lg lg:min-h-0">
      <div className="flex flex-wrap items-center justify-between gap-sm">
        <ChipGroup label="Screen">
          {previews.map((p) => (
            <Chip key={p.value} label={p.label} kind="choice" selected={screen === p.value} onSelectedChange={() => setScreen(p.value)} />
          ))}
        </ChipGroup>
        <div className="flex">
          {!fit.two && <IconButton icon={theme === "light" ? "darkMode" : "lightMode"} semanticLabel={theme === "light" ? "Show dark" : "Show light"} variant="surface" onClick={() => setTheme((t) => (t === "light" ? "dark" : "light"))} />}
          <IconButton icon="textDirection" semanticLabel={rtl ? "Show left to right" : "Show right to left"} variant="surface" onClick={() => setRtl((r) => !r)} />
        </div>
      </div>
      <div ref={ref} className="flex min-h-0 flex-1 items-start justify-center gap-xl overflow-hidden">
        {(fit.two ? (["light", "dark"] as const) : [theme]).map((t) => (
          <BrandPhone key={t} state={state} screen={screen} theme={t} rtl={rtl} scale={fit.scale} version={version} />
        ))}
      </div>
    </section>
  );
}

function Studio() {
  const [state, setState] = React.useState<State | null>(null);
  const [open, setOpen] = React.useState(true);
  const [project, setProject] = React.useState<Project | null>(null);
  const [found, setFound] = React.useState<Found | null>(null);
  const [step, setStep] = React.useState(0);
  const [version, setVersion] = React.useState(1);
  const [sending, setSending] = React.useState(false);
  const [error, setError] = React.useState<string | null>(null);
  const panel = React.useRef<HTMLDivElement>(null);

  // Typing shows at once; the server answers with the colours worked out.
  const pending = React.useRef<Patch>({});
  const timer = React.useRef<ReturnType<typeof setTimeout> | null>(null);
  const flush = React.useCallback(async () => {
    timer.current = null;
    const patch = pending.current;
    pending.current = {};
    try {
      const s = await api<State>("brand", patch);
      if (!timer.current) setState(s);
      setError(null);
    } catch (e) {
      setError((e as Error).message);
    }
  }, []);
  const set = React.useCallback(
    (patch: Patch) => {
      pending.current = { ...pending.current, ...patch, ...(patch.github ? { github: { ...pending.current.github, ...patch.github } } : {}) };
      setState((s) => s && { ...s, brand: { ...s.brand, ...patch, github: { ...s.brand.github, ...patch.github } } as Brand });
      if (timer.current) clearTimeout(timer.current);
      timer.current = setTimeout(flush, 120);
    },
    [flush],
  );

  React.useEffect(() => {
    const stop = listen((s) => {
      if (!timer.current) setState(s);
    }, setOpen);
    api<Project>("project").then(setProject, () => {});
    return stop;
  }, []);

  useFonts(state ? [state.brand.font, state.brand.arabicFont] : []);

  const go = (to: number) => {
    setStep(to);
    panel.current?.scrollTo({ top: 0 });
    // First look at the last step: fill in what can be known.
    if (to === 3 && state) {
      const g = state.brand.github;
      const github: Partial<Github> = {};
      if (!g.branch) {
        github.branch = `design-system/${state.slug}`;
        github.target = project?.repo ? "existing" : project?.gh ? "new" : "local";
        if (github.target === "new") github.repo = state.slug;
      }
      if (Object.keys(github).length) set({ github });
    }
  };

  const generate = async () => {
    if (timer.current) {
      clearTimeout(timer.current);
      timer.current = null;
    }
    setSending(true);
    try {
      setState(await api<State>("generate", pending.current));
      pending.current = {};
      setError(null);
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setSending(false);
    }
  };

  if (!state)
    return (
      <div className="flex min-h-dvh items-center justify-center p-xl">
        {open && hasToken ? <Spinner semanticLabel="Opening" /> : <Notice status="warning" title="Contrast Studio is not running" message="Open it from Claude Code with /contrast:studio, then use the address it gives you." className="max-w-[480px]" />}
      </div>
    );

  const g = state.brand.github;
  const ready = g.branch.trim() !== "" && (g.target !== "new" || g.repo.trim() !== "");
  const props = { state, set, found };
  return (
    <div className="grid min-h-dvh grid-rows-[auto_minmax(0,1fr)] bg-canvas lg:h-dvh lg:grid-cols-[440px_minmax(0,1fr)] lg:grid-rows-1">
      <main className="flex min-h-0 flex-col border-e border-border-subtle bg-canvas">
        <div className="flex h-[64px] shrink-0 items-center justify-between px-xl">
          <ContrastLogo height={24} />
          <span className="text-label-medium text-text-secondary">Studio</span>
        </div>
        <div ref={panel} className="flex min-h-0 flex-1 flex-col gap-xl overflow-y-auto px-xl pt-sm pb-xl [&>*]:shrink-0">
          {!open && <Notice status="warning" title="Contrast Studio has closed" message="Your choices are saved. Start it again from Claude Code with /contrast:studio." />}
          {state.submitted ? (
            <Building state={state} onEdit={() => void api<State>("reopen", {}).then(setState)} />
          ) : (
            <>
              <StepIndicator steps={steps} current={step} />
              {step === 0 && <BrandStep {...props} setFound={setFound} version={version} bump={() => setVersion((v) => v + 1)} />}
              {step === 1 && <ColourStep {...props} />}
              {step === 2 && <TypeStep {...props} />}
              {step === 3 && <ProjectStep state={state} set={set} project={project} />}
            </>
          )}
        </div>
        {!state.submitted && (
          <div className="shrink-0 border-t border-border-subtle bg-surface px-xl py-md">
            {error && <FieldError message={error} className="mb-sm" />}
            <div className="flex items-center gap-sm">
              {step > 0 && <Button label="Back" variant="secondary" onClick={() => go(step - 1)} />}
              <Button
                className="flex-1"
                size="medium"
                label={step < 3 ? "Next" : "Generate with Claude"}
                loading={sending}
                disabled={step === 3 && !ready}
                onClick={() => (step < 3 ? go(step + 1) : void generate())}
              />
            </div>
          </div>
        )}
      </main>
      <Stage state={state} version={version} />
    </div>
  );
}

// The page itself follows the computer's theme; the phones show both.
document.documentElement.classList.add(matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light");
createRoot(document.getElementById("root")!).render(<Studio />);
