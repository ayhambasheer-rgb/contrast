"use client";

import * as React from "react";
import {
  Button,
  IconButton,
  TextField,
  SearchField,
  Checkbox,
  RadioGroup,
  Switch,
  Chip,
  SegmentedControl,
  QuantityStepper,
  Slider,
  RatingInput,
  DateField,
  FavoriteButton,
  ActionBar,
  PromoCodeField,
  ChecklistItem,
  AddOnCard,
  OptionTile,
  SelectCard,
  OptionChip,
  SuggestionChip,
  ChipGroup,
  RangeSlider,
  Avatar,
  Price,
  Tag,
} from "@/components/contrast";

const Row = ({ children }: { children: React.ReactNode }) => <div className="flex flex-wrap items-center justify-center gap-md">{children}</div>;
const Col = ({ children }: { children: React.ReactNode }) => <div className="flex w-full flex-col gap-lg">{children}</div>;

function ButtonStates() {
  const [loading, setLoading] = React.useState(false);
  return (
    <div className="flex flex-col items-center gap-md">
      <Row>
        <Button label="Continue" trailingIcon="forward" />
        <Button label="Save" icon="check" />
        <Button
          label={loading ? "Paying" : "Pay"}
          loading={loading}
          onClick={() => {
            setLoading(true);
            setTimeout(() => setLoading(false), 1800);
          }}
        />
      </Row>
      <Row>
        <Button label="Disabled" disabled />
        <Button label="Disabled" variant="secondary" disabled />
        <Button label="Disabled" variant="destructive" disabled />
      </Row>
    </div>
  );
}

function IconToggle() {
  const [saved, setSaved] = React.useState(true);
  return (
    <Row>
      <IconButton icon="favorite" selectedIcon="favoriteFilled" selected={saved} semanticLabel="Save" onClick={() => setSaved((s) => !s)} />
      <IconButton icon="bookmark" selected={!saved} semanticLabel="Bookmark" onClick={() => setSaved((s) => !s)} variant="outlined" />
      <IconButton icon="delete" semanticLabel="Delete" disabled />
    </Row>
  );
}

function CheckboxDemo() {
  const [a, setA] = React.useState<boolean | "indeterminate">(true);
  const [c, setC] = React.useState<boolean | "indeterminate">(false);
  return (
    <Col>
      <div>
        <Checkbox label="Email me order updates" checked={a} onCheckedChange={setA} />
        <Checkbox label="Select all" checked="indeterminate" onCheckedChange={() => {}} />
        <Checkbox
          label="I accept the terms"
          description="You can read them before you continue."
          checked={c}
          onCheckedChange={setC}
          error={c === true ? undefined : "Accept the terms to continue."}
        />
        <Checkbox label="Unavailable" checked disabled />
      </div>
    </Col>
  );
}

function RadioDemo() {
  const [v, setV] = React.useState("standard");
  return (
    <RadioGroup
      label="Delivery"
      value={v}
      onValueChange={setV}
      className="w-full"
      options={[
        { value: "standard", label: "Standard", description: "3–5 days · Free" },
        { value: "express", label: "Express", description: "Tomorrow · 9.00" },
        { value: "pickup", label: "Pickup", description: "Unavailable here", disabled: true },
      ]}
    />
  );
}

function SwitchDemo() {
  const [a, setA] = React.useState(true);
  const [b, setB] = React.useState(false);
  return (
    <div className="w-full">
      <Switch label="Notifications" description="Order updates and messages" checked={a} onCheckedChange={setA} />
      <Switch label="Dark mode" checked={b} onCheckedChange={setB} />
      <Switch label="Location" checked disabled />
      <Switch label="Bluetooth" disabled />
    </div>
  );
}

function FilterChips() {
  const [sel, setSel] = React.useState<string[]>(["In stock"]);
  return (
    <Row>
      {["In stock", "On sale", "Free delivery"].map((f) => (
        <Chip key={f} label={f} selected={sel.includes(f)} onSelectedChange={(on) => setSel((s) => (on ? [...s, f] : s.filter((x) => x !== f)))} />
      ))}
    </Row>
  );
}

function ChoiceChips() {
  const [size, setSize] = React.useState("M");
  return (
    <div role="radiogroup" aria-label="Size" className="flex flex-wrap justify-center gap-md">
      {["S", "M", "L", "XL"].map((s) => (
        <Chip key={s} label={s} kind="choice" selected={size === s} onSelectedChange={() => setSize(s)} />
      ))}
    </div>
  );
}

function InputChips() {
  const [people, setPeople] = React.useState(["Alex", "Sam", "Noor"]);
  return (
    <Row>
      {people.map((p) => (
        <Chip key={p} label={p} kind="input" onDelete={() => setPeople((x) => x.filter((y) => y !== p))} />
      ))}
      {people.length === 0 && <Button label="Reset" variant="tertiary" size="small" onClick={() => setPeople(["Alex", "Sam", "Noor"])} />}
      <Chip label="Disabled" disabled />
    </Row>
  );
}

function Segmented3() {
  const [v, setV] = React.useState("day");
  return (
    <SegmentedControl
      label="Range"
      value={v}
      onValueChange={setV}
      segments={[
        { value: "day", label: "Day" },
        { value: "week", label: "Week" },
        { value: "month", label: "Month" },
      ]}
    />
  );
}

function Segmented2() {
  const [a, setA] = React.useState("upcoming");
  const [b, setB] = React.useState("list");
  return (
    <Col>
      <SegmentedControl label="When" value={a} onValueChange={setA} segments={[{ value: "upcoming", label: "Upcoming" }, { value: "past", label: "Past" }]} />
      <SegmentedControl label="View" value={b} onValueChange={setB} segments={[{ value: "list", label: "List", icon: "grid" }, { value: "map", label: "Map", icon: "location" }]} />
      <SegmentedControl label="Disabled" value="a" onValueChange={() => {}} disabled segments={[{ value: "a", label: "Disabled" }, { value: "b", label: "Control" }]} />
    </Col>
  );
}

function Stepper() {
  const [q, setQ] = React.useState(1);
  const [x, setX] = React.useState(1);
  return (
    <Col>
      <div className="flex items-center justify-between gap-lg">
        <span className="text-body-large">Quantity, from 1</span>
        <QuantityStepper value={q} onValueChange={setQ} min={1} max={10} semanticLabel="Quantity" />
      </div>
      <div className="flex items-center justify-between gap-lg">
        <span className="text-body-large">Extras, from 0</span>
        <QuantityStepper value={x} onValueChange={setX} semanticLabel="Extras" />
      </div>
    </Col>
  );
}

function SliderDemo() {
  const [v, setV] = React.useState(0.4);
  const [km, setKm] = React.useState(20);
  return (
    <Col>
      <Slider label="Volume" value={v} onValueChange={setV} />
      <Slider label="Distance" value={km} min={0} max={50} divisions={10} format={(x) => `${Math.round(x)} km`} onValueChange={setKm} />
      <Slider label="Disabled" value={0.6} onValueChange={() => {}} disabled />
    </Col>
  );
}

function Rate() {
  const [v, setV] = React.useState(0);
  return <RatingInput value={v} onValueChange={setV} />;
}

function DateDemo() {
  const [d, setD] = React.useState<Date | undefined>(new Date(2027, 0, 6));
  return (
    <div className="w-full">
      <DateField label="Delivery date" value={d} onChange={setD} first={new Date(2027, 0, 1)} last={new Date(2027, 2, 1)} helper="We deliver Monday to Saturday." />
    </div>
  );
}

function Favorites() {
  const [a, setA] = React.useState(false);
  const [b, setB] = React.useState(true);
  return (
    <Row>
      <FavoriteButton selected={a} onSelectedChange={setA} />
      <div className="flex h-[120px] w-[200px] items-start justify-end rounded-card bg-surface-inverse p-xs">
        <FavoriteButton selected={b} onSelectedChange={setB} onImage />
      </div>
    </Row>
  );
}

/** A strip of page for a floating bar to sit over. */
const Page = ({ children }: { children: React.ReactNode }) => (
  <div className="w-full overflow-hidden rounded-card border border-border-subtle bg-canvas">
    <p className="px-lg pt-lg pb-sm text-body-medium text-text-secondary">The page scrolls under the bar.</p>
    {children}
  </div>
);

function ActionBarPrice() {
  return (
    <Page>
      <ActionBar price="49.00" original="69.00" actionLabel="Add to cart" />
    </Page>
  );
}

function ActionBarStyles() {
  const [q, setQ] = React.useState(1);
  return (
    <Col>
      <Page>
        <ActionBar price={(49 * q).toFixed(2)} quantity={q} onQuantity={setQ} actionLabel="Update cart" />
      </Page>
      <Page>
        <ActionBar variant="label" price="120.00" unit="/ night" actionLabel="Book" />
      </Page>
      <Page>
        <ActionBar variant="full" actionLabel="Continue" />
      </Page>
    </Col>
  );
}

function Promo() {
  const [code, setCode] = React.useState<string>();
  const [error, setError] = React.useState<string>();
  return (
    <div className="w-full">
      <PromoCodeField
        applied={code}
        appliedSummary="20% off your order"
        error={error}
        onChange={() => setError(undefined)}
        onApply={(c) => (c.trim().toUpperCase() === "SAVE20" ? setCode("SAVE20") : setError("This code has expired."))}
        onRemove={() => setCode(undefined)}
      />
    </div>
  );
}

function Todos() {
  const [done, setDone] = React.useState<string[]>(["Choose a delivery day"]);
  return (
    <div className="flex w-full flex-col gap-sm">
      {[
        ["Choose a delivery day", undefined],
        ["Confirm your address", "We deliver to 12 Palm St"],
        ["Add a note for the courier", undefined],
      ].map(([t, sub]) => (
        <ChecklistItem key={t} title={t!} subtitle={sub} done={done.includes(t!)} onDoneChange={(on) => setDone((d) => (on ? [...d, t!] : d.filter((x) => x !== t)))} />
      ))}
    </div>
  );
}

function AddOns() {
  const [wrap, setWrap] = React.useState(true);
  const [card, setCard] = React.useState(false);
  return (
    <div className="flex w-full flex-col gap-md">
      <AddOnCard title="Gift wrapping" price="4.00" unit="per item" checked={wrap} onCheckedChange={setWrap} />
      <AddOnCard title="Handwritten card" price="2.00" checked={card} onCheckedChange={setCard} />
    </div>
  );
}

function OptionTiles() {
  const [v, setV] = React.useState("standard");
  return (
    <div role="radiogroup" aria-label="Delivery" className="flex w-full flex-col gap-sm">
      <OptionTile icon="cart" title="Standard" subtitle="3–5 days" trailing={<Price amount="Free" />} selected={v === "standard"} onSelect={() => setV("standard")} />
      <OptionTile icon="time" title="Express" subtitle="Tomorrow" trailing={<Price amount="9.00" />} selected={v === "express"} onSelect={() => setV("express")} />
      <OptionTile icon="location" title="Pickup" subtitle="Unavailable here" selected={false} disabled />
    </div>
  );
}

function SelectCards() {
  const [v, setV] = React.useState("sam");
  return (
    <div role="radiogroup" aria-label="Stylist" className="flex w-full flex-col gap-md">
      <SelectCard leading={<Avatar name="Sam Lee" decorative />} title="Sam Lee" subtitle="Senior stylist" tag={<Tag label="Next free" />} selected={v === "sam"} onSelect={() => setV("sam")} onInfo={() => {}} infoLabel="About Sam Lee" />
      <SelectCard leading={<Avatar name="Noor Hassan" decorative />} title="Noor Hassan" subtitle="Stylist" selected={v === "noor"} onSelect={() => setV("noor")} onInfo={() => {}} infoLabel="About Noor Hassan" />
    </div>
  );
}

function OptionChips() {
  const [size, setSize] = React.useState("M");
  const [weight, setWeight] = React.useState("500 g");
  return (
    <div className="flex flex-col gap-lg">
      <div role="radiogroup" aria-label="Size" className="flex flex-wrap justify-center gap-sm">
        {["S", "M", "L", "XL"].map((s) => (
          <OptionChip key={s} label={s} selected={size === s} onSelect={() => setSize(s)} available={s !== "XL"} />
        ))}
      </div>
      <div role="radiogroup" aria-label="Weight" className="flex flex-wrap justify-center gap-sm">
        {[
          ["250 g", "7.00"],
          ["500 g", "12.00"],
          ["1 kg", "21.00"],
        ].map(([w, p]) => (
          <OptionChip key={w} label={w} detail={p} selected={weight === w} onSelect={() => setWeight(w)} />
        ))}
      </div>
    </div>
  );
}

function ChipGroupDemo() {
  const [sel, setSel] = React.useState<string[]>(["In stock", "Cotton"]);
  return (
    <ChipGroup label="Filters">
      {["In stock", "On sale", "Free delivery", "Linen", "Cotton", "New"].map((f) => (
        <Chip key={f} label={f} selected={sel.includes(f)} onSelectedChange={(on) => setSel((s) => (on ? [...s, f] : s.filter((x) => x !== f)))} />
      ))}
    </ChipGroup>
  );
}

function RangeDemo() {
  const [v, setV] = React.useState<[number, number]>([20, 80]);
  return <RangeSlider className="w-full" label="Price" value={v} onValueChange={setV} min={0} max={200} divisions={20} />;
}

export const inputDemos: Record<string, () => React.ReactNode> = {
  "button:variants": () => (
    <Row>
      <Button label="Primary" />
      <Button label="Secondary" variant="secondary" />
      <Button label="Outlined" variant="outlined" />
      <Button label="Tertiary" variant="tertiary" />
      <Button label="Delete" variant="destructive" />
    </Row>
  ),
  "button:sizes": () => (
    <Row>
      <Button label="Small" size="small" />
      <Button label="Medium" size="medium" />
      <Button label="Large" />
    </Row>
  ),
  "button:states": () => <ButtonStates />,
  "button:expand": () => <Button label="Pay now" expand />,
  "icon-button:variants": () => (
    <Row>
      <IconButton icon="share" semanticLabel="Share" />
      <IconButton icon="filter" semanticLabel="Filter" variant="tonal" badge={2} />
      <IconButton icon="add" semanticLabel="Add" variant="filled" />
      <IconButton icon="edit" semanticLabel="Edit" variant="outlined" />
      <IconButton icon="back" semanticLabel="Back" variant="surface" />
    </Row>
  ),
  "icon-button:toggle": () => <IconToggle />,
  "favorite-button:basic": () => <Favorites />,
  "action-bar:price": () => <ActionBarPrice />,
  "action-bar:styles": () => <ActionBarStyles />,
  "promo-code-field:basic": () => <Promo />,
  "checklist-item:basic": () => <Todos />,
  "add-on-card:basic": () => <AddOns />,
  "option-tile:basic": () => <OptionTiles />,
  "select-card:basic": () => <SelectCards />,
  "option-chip:basic": () => <OptionChips />,
  "suggestion-chip:basic": () => (
    <Row>
      <SuggestionChip kind="recent" label="linen" />
      <SuggestionChip kind="popular" label="canvas tote" />
      <SuggestionChip label="Where is my order?" />
    </Row>
  ),
  "chip-group:basic": () => <ChipGroupDemo />,
  "range-slider:basic": () => <RangeDemo />,
  "text-field:basic": () => (
    <Col>
      <TextField label="Full name" hint="As on your ID" autoComplete="name" />
      <TextField label="Email" hint="name@example.com" helper="We send the receipt here." prefixIcon="mail" type="email" autoComplete="email" />
    </Col>
  ),
  "text-field:states": () => (
    <Col>
      <TextField label="Password" obscure defaultValue="abc" error="Use at least 8 characters, including a number." />
      <TextField label="Company" optional />
      <TextField label="Account ID" defaultValue="AC-20931" disabled />
    </Col>
  ),
  "text-field:multiline": () => <TextField label="Note" hint="Add delivery instructions" optional maxLines={4} maxLength={140} />,
  "search-field:basic": () => (
    <Col>
      <SearchField hint="Search orders" defaultValue="linen" />
      <SearchField hint="Search" disabled />
    </Col>
  ),
  "checkbox:states": () => <CheckboxDemo />,
  "radio-group:basic": () => <RadioDemo />,
  "switch:states": () => <SwitchDemo />,
  "chip:filter": () => <FilterChips />,
  "chip:choice": () => <ChoiceChips />,
  "chip:input": () => <InputChips />,
  "segmented-control:basic": () => <Segmented3 />,
  "segmented-control:two": () => <Segmented2 />,
  "quantity-stepper:basic": () => <Stepper />,
  "slider:basic": () => <SliderDemo />,
  "rating-input:basic": () => <Rate />,
  "date-field:basic": () => <DateDemo />,
  "date-field:states": () => (
    <Col>
      <DateField label="Date of birth" error="Enter your date of birth." />
      <DateField label="Start date" disabled />
    </Col>
  ),
};
