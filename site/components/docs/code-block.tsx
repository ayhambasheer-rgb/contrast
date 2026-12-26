import * as React from "react";
import { cn } from "@/lib/utils";
import { CopyButton } from "./copy-button";

const KEYWORDS = new Set(
  "abstract as async await break case catch class const continue default do else enum export extends false final for if import in is late new null required return static super switch this throw true try var void while with yield get set factory".split(" "),
);

/**
 * Monotone syntax highlighting: keywords bold, types semibold, strings and
 * comments secondary — weight and ink, never hue.
 */
function highlight(code: string, lang: string) {
  const out: React.ReactNode[] = [];
  const shell = lang === "sh" || lang === "text";
  const comment = shell || lang === "yaml" ? String.raw`(?:^|\s)#[^\n]*` : String.raw`\/\/[^\n]*|\/\*[\s\S]*?\*\/`;
  const re = shell
    ? new RegExp(String.raw`(${comment})|("[^"\n]*"|'[^'\n]*')|(\s--?[\w-]+)|(\/[\w:-]+)`, "gm")
    : new RegExp(String.raw`(${comment})|('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")|\b([A-Z][A-Za-z0-9_]*)\b|\b([a-z_][A-Za-z0-9_]*)\b`, "gm");
  let last = 0;
  let m: RegExpExecArray | null;
  let k = 0;
  while ((m = re.exec(code))) {
    if (m.index > last) out.push(code.slice(last, m.index));
    const [t] = m;
    if (m[1]) out.push(<span key={k++} className="italic text-text-secondary">{t}</span>);
    else if (m[2]) out.push(<span key={k++} className="text-text-secondary">{t}</span>);
    else if (shell) out.push(<span key={k++} className="font-semibold">{t}</span>);
    else if (m[3]) out.push(<span key={k++} className="font-semibold">{t}</span>);
    else if (m[4]) out.push(KEYWORDS.has(t) ? <span key={k++} className="font-bold">{t}</span> : t);
    else out.push(t);
    last = m.index + t.length;
  }
  out.push(code.slice(last));
  return out;
}

export function CodeBlock({ code, lang = "dart", title, className, bare }: { code: string; lang?: string; title?: string; className?: string; bare?: boolean }) {
  return (
    <div dir="ltr" className={cn("group relative overflow-hidden text-start text-text-primary", !bare && "rounded-lg border border-border-subtle bg-surface-sunken", className)}>
      {title && (
        <div className="flex h-[40px] items-center border-b border-border-subtle px-lg text-label-medium text-text-secondary">{title}</div>
      )}
      <CopyButton value={code} className={cn("absolute end-sm z-10 bg-surface-sunken", title ? "top-[2px]" : "top-sm")} />
      <pre dir="ltr" className="overflow-x-auto p-lg pe-[52px] text-[13px] leading-[1.6]">
        <code>{highlight(code, lang)}</code>
      </pre>
    </div>
  );
}
