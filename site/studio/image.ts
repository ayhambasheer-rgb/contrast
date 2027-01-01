// Reads a logo in the browser, which can decode any image: its colours, a
// trimmed PNG for Flutter, and how it will fare on a dark page.

export interface ReadLogo {
  png: string;
  svg?: string;
  colors: string[];
  onDark: "same" | "tint" | "tile";
}

const load = (src: string) =>
  new Promise<HTMLImageElement>((ok, no) => {
    const img = new Image();
    img.onload = () => ok(img);
    img.onerror = () => no(new Error("That image could not be read. Try a PNG or an SVG."));
    img.src = src;
  });

/** A file or the bytes the server fetched. */
export async function readLogo(blob: Blob): Promise<ReadLogo> {
  if (blob.size > 8 * 1024 * 1024) throw new Error("That file is too large (8 MB at most).");
  const isSvg = blob.type === "image/svg+xml";
  let svg = isSvg ? await blob.text() : undefined;
  if (svg && !/<svg[^>]*\swidth=/i.test(svg)) {
    // Without a size some browsers draw nothing: take it from the viewBox.
    const box = svg.match(/viewBox=["']\s*[\d.-]+[ ,]+[\d.-]+[ ,]+([\d.]+)[ ,]+([\d.]+)/i);
    if (box) svg = svg.replace(/<svg/i, `<svg width="${box[1]}" height="${box[2]}"`);
  }
  const url = URL.createObjectURL(svg ? new Blob([svg], { type: "image/svg+xml" }) : blob);
  try {
    const img = await load(url);
    const w0 = img.naturalWidth || 512;
    const h0 = img.naturalHeight || 512;
    const k = isSvg ? Math.min(512 / h0, 2048 / w0) : Math.min(1, 512 / h0, 2048 / w0);
    const c = document.createElement("canvas");
    c.width = Math.max(1, Math.round(w0 * k));
    c.height = Math.max(1, Math.round(h0 * k));
    const g = c.getContext("2d", { willReadFrequently: true })!;
    g.drawImage(img, 0, 0, c.width, c.height);
    const px = g.getImageData(0, 0, c.width, c.height);

    // Trim empty edges, so 24px tall means the logo is 24px tall.
    let x0 = c.width, y0 = c.height, x1 = -1, y1 = -1;
    for (let y = 0; y < c.height; y++)
      for (let x = 0; x < c.width; x++)
        if (px.data[(y * c.width + x) * 4 + 3] > 8) {
          x0 = Math.min(x0, x); x1 = Math.max(x1, x);
          y0 = Math.min(y0, y); y1 = Math.max(y1, y);
        }
    if (x1 < 0) throw new Error("That image is empty.");
    const t = document.createElement("canvas");
    t.width = x1 - x0 + 1;
    t.height = y1 - y0 + 1;
    t.getContext("2d")!.drawImage(c, x0, y0, t.width, t.height, 0, 0, t.width, t.height);

    const read = colours(px);
    return { png: t.toDataURL("image/png").split(",")[1], svg, colors: read.colors, onDark: read.onDark };
  } finally {
    URL.revokeObjectURL(url);
  }
}

function colours(px: ImageData): Pick<ReadLogo, "colors" | "onDark"> {
  const bins = new Map<number, { n: number; r: number; g: number; b: number }>();
  let solid = 0, coloured = 0, lost = 0;
  const step = Math.max(1, Math.floor((px.width * px.height) / 60000));
  for (let i = 0; i < px.data.length; i += 4 * step) {
    if (px.data[i + 3] < 200) continue;
    const [r, g, b] = [px.data[i], px.data[i + 1], px.data[i + 2]];
    solid++;
    // Parts that would vanish on a black page (under 2:1).
    if (luminance(r, g, b) < 0.05) lost++;
    if (Math.max(r, g, b) - Math.min(r, g, b) < 28) continue;
    coloured++;
    const key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
    const bin = bins.get(key) ?? { n: 0, r: 0, g: 0, b: 0 };
    bin.n++; bin.r += r; bin.g += g; bin.b += b;
    bins.set(key, bin);
  }
  const kept: { n: number; rgb: [number, number, number] }[] = [];
  for (const b of [...bins.values()].sort((a, z) => z.n - a.n)) {
    const rgb: [number, number, number] = [b.r / b.n, b.g / b.n, b.b / b.n];
    const near = kept.find((k) => Math.hypot(k.rgb[0] - rgb[0], k.rgb[1] - rgb[1], k.rgb[2] - rgb[2]) < 64);
    if (near) near.n += b.n;
    else if (kept.length < 12) kept.push({ n: b.n, rgb });
  }
  const colors = kept
    .filter((k) => k.n > solid * 0.01)
    .sort((a, z) => z.n - a.n)
    .slice(0, 5)
    .map((k) => `#${k.rgb.map((v) => Math.round(v).toString(16).padStart(2, "0")).join("").toUpperCase()}`);
  const mono = coloured < solid * 0.03;
  return { colors, onDark: lost < solid * 0.1 ? "same" : mono ? "tint" : "tile" };
}

function luminance(...rgb: number[]) {
  const [r, g, b] = rgb.map((c) => (c / 255 <= 0.04045 ? c / 255 / 12.92 : ((c / 255 + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** The server's answer to `image` as a Blob. */
export function toBlob(r: { type: string; data: string }) {
  const raw = atob(r.data);
  const bytes = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
  return new Blob([bytes], { type: r.type });
}
