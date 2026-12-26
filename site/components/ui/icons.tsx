// Hugeicons stroke-rounded stand-ins for the glyphs shadcn/ui primitives
// import, so no Lucide (or Material) glyph ships with the site.
import * as React from "react";
import { HugeiconsIcon } from "@hugeicons/react";
import {
  ArrowDown01Icon,
  ArrowLeft01Icon,
  ArrowRight01Icon,
  Cancel01Icon,
  Search01Icon,
  Tick02Icon,
} from "@hugeicons/core-free-icons";

type P = { className?: string } & Omit<React.SVGProps<SVGSVGElement>, "ref" | "strokeWidth">;
const make = (icon: typeof Tick02Icon, name: string) => {
  const C = ({ className, ...rest }: P) => (
    <HugeiconsIcon icon={icon} size={24} strokeWidth={1.5} className={className} aria-hidden {...rest} />
  );
  C.displayName = name;
  return C;
};

export const CheckIcon = make(Tick02Icon, "CheckIcon");
export const ChevronDownIcon = make(ArrowDown01Icon, "ChevronDownIcon");
export const ChevronLeftIcon = make(ArrowLeft01Icon, "ChevronLeftIcon");
export const ChevronRightIcon = make(ArrowRight01Icon, "ChevronRightIcon");
export const SearchIcon = make(Search01Icon, "SearchIcon");
export const XIcon = make(Cancel01Icon, "XIcon");
