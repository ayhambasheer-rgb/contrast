import fs from "node:fs";
import path from "node:path";
import type { Metadata } from "next";
import { C, Callout, H2, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";
import { FlutterGallery } from "@/components/docs/flutter-gallery";

export const metadata: Metadata = { title: "Live Flutter gallery" };

export default function Gallery() {
  const built = fs.existsSync(path.join(process.cwd(), "public/flutter/index.html"));
  return (
    <>
      <PageHeader
        eyebrow="Getting started"
        title="Live Flutter gallery"
        description="The real thing: the example/ gallery app compiled to the web with Flutter, running the actual package:contrast widgets. Compare it with the React previews on this site."
      />
      {built ? (
        <FlutterGallery />
      ) : (
        <Callout icon="warning" title="The Flutter build is not in this deployment">
          <p>Build it with Flutter ≥ 3.35 and redeploy:</p>
        </Callout>
      )}
      <H2 id="build">Rebuild</H2>
      <P className="mt-md">
        The gallery is built by <C>site/scripts/build-flutter.sh</C> and committed under <C>site/public/flutter/</C> (about 18 MB) so hosts without Flutter can serve it as static files.
      </P>
      <CodeBlock className="mt-md" lang="sh" code={`# from the repository root
FLUTTER=/path/to/flutter site/scripts/build-flutter.sh
# = flutter build web --release --no-web-resources-cdn --pwa-strategy=none --base-href /flutter/`} />
      <P className="mt-md text-text-secondary">
        Query parameters: <C>?page=0..3</C> (Foundations, Components, Patterns, Guidelines), <C>&amp;theme=dark</C>, <C>&amp;dir=rtl</C>.
      </P>
      <Pager href="/docs/gallery" />
    </>
  );
}
