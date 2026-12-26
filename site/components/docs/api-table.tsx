import { getApi, type ApiCtor } from "@/lib/docs/api";
import { DocText } from "./page";

function Params({ ctor }: { ctor: ApiCtor }) {
  if (!ctor.params.length) return <p className="text-body-medium text-text-secondary">No parameters.</p>;
  return (
    <div className="overflow-x-auto rounded-lg border border-border-subtle bg-surface">
      <table className="w-full min-w-[640px] border-collapse text-body-small">
        <thead className="bg-surface-sunken">
          <tr className="text-start">
            {["Parameter", "Type", "Default", "Description"].map((h) => (
              <th key={h} scope="col" className="h-[40px] border-b border-border-subtle px-md text-start text-label-small uppercase tracking-[0.2px] text-text-secondary">
                {h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {ctor.params.map((p) => (
            <tr key={p.name} className="border-b border-border-subtle last:border-0 align-top">
              <td className="px-md py-sm">
                <code className="font-mono text-[12.5px] font-semibold">{p.name}</code>
                {p.required && <span className="ms-xs rounded-control border border-border-strong px-[6px] text-[11px] font-semibold">required</span>}
              </td>
              <td className="px-md py-sm">
                <code dir="ltr" className="font-mono text-[12.5px] text-text-secondary">{p.type || "—"}</code>
              </td>
              <td className="px-md py-sm">
                <code dir="ltr" className="font-mono text-[12.5px] text-text-secondary">{p.default ?? "—"}</code>
              </td>
              <td className="px-md py-sm text-text-primary">
                <DocText text={p.doc} />
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/** The API of a Dart class or enum, extracted from the Flutter source (scripts/api.mjs). */
export function ApiTable({ name }: { name: string }) {
  const a = getApi(name);
  if (!a) return null;
  if (a.kind === "enum") {
    return (
      <div className="flex flex-col gap-sm">
        <h4 className="font-mono text-label-large">enum {name}</h4>
        <ul className="divide-y divide-border-subtle overflow-hidden rounded-lg border border-border-subtle bg-surface">
          {a.values.map((v) => (
            <li key={v.name} className="flex flex-col gap-xxs px-md py-sm sm:flex-row sm:gap-lg">
              <code className="w-[160px] shrink-0 font-mono text-[12.5px] font-semibold">.{v.name}</code>
              <span className="text-body-small">
                <DocText text={v.doc} />
              </span>
            </li>
          ))}
        </ul>
      </div>
    );
  }
  const entries = [...a.constructors, ...a.statics];
  return (
    <div className="flex flex-col gap-lg">
      {entries.map((c) => (
        <div key={c.name} className="flex flex-col gap-sm">
          <h4 className="font-mono text-label-large" dir="ltr">
            {c.returns ? `static ${c.returns} ` : ""}
            {c.name}(…)
          </h4>
          {c.doc && (
            <p className="text-body-small text-text-secondary">
              <DocText text={c.doc} />
            </p>
          )}
          <Params ctor={c} />
        </div>
      ))}
    </div>
  );
}
