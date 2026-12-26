import * as React from "react";
import ReactMarkdown from "react-markdown";
import remarkGfm from "remark-gfm";
import GithubSlugger from "github-slugger";
import { CodeBlock } from "./code-block";

function text(children: React.ReactNode): string {
  return React.Children.toArray(children)
    .map((c) => (typeof c === "string" ? c : React.isValidElement<{ children?: React.ReactNode }>(c) ? text(c.props.children) : ""))
    .join("");
}

/** Renders GUIDELINES markdown in the Contrast prose style, with heading anchors. */
export function Markdown({ source }: { source: string }) {
  const slugger = new GithubSlugger();
  const heading = (Tag: "h2" | "h3" | "h4") =>
    function H({ children }: { children?: React.ReactNode }) {
      const id = slugger.slug(text(children)).replace(/-+/g, "-");
      return (
        <Tag id={id}>
          <a href={`#${id}`} className="!font-[inherit] !no-underline hover:!underline">
            {children}
          </a>
        </Tag>
      );
    };
  return (
    <div className="prose-contrast">
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        components={{
          h1: heading("h2"),
          h2: heading("h2"),
          h3: heading("h3"),
          h4: heading("h4"),
          a: ({ href, children }) => {
            const h = href?.startsWith("#") ? href.replace(/-+/g, "-") : href;
            return <a href={h}>{children}</a>;
          },
          pre: ({ children }) => {
            const el = React.Children.only(children) as React.ReactElement<{ className?: string; children?: React.ReactNode }>;
            const lang = el.props.className?.replace("language-", "") ?? "dart";
            return <CodeBlock code={text(el.props.children).replace(/\n$/, "")} lang={lang} />;
          },
        }}
      >
        {source}
      </ReactMarkdown>
    </div>
  );
}
