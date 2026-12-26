"use client";

import * as React from "react";
import {
  Button,
  Chip,
  Notice,
  SegmentedControl,
  Switch,
  TextField,
  Pass,
  RatingSummary,
  QuantityStepper,
  BottomNav,
  ChatBubble,
  ToastProvider,
  useToast,
  Tag,
  StepIndicator,
} from "@/components/contrast";

function Panel({ title, children, className = "" }: { title: string; children: React.ReactNode; className?: string }) {
  return (
    <section className={`flex flex-col gap-lg rounded-card border border-border-subtle bg-surface p-xl ${className}`}>
      <h2 className="text-label-small uppercase tracking-[0.2px] text-text-secondary">{title}</h2>
      {children}
    </section>
  );
}

function ToastButton() {
  const t = useToast();
  return <Button label="Remove item" variant="secondary" icon="delete" onClick={() => t.show({ message: "Item removed", actionLabel: "Undo" })} />;
}

/** The home page's live wall of components. */
export function Showcase() {
  const [range, setRange] = React.useState("week");
  const [chips, setChips] = React.useState(["In stock"]);
  const [n, setN] = React.useState(true);
  const [q, setQ] = React.useState(2);
  const [nav, setNav] = React.useState(0);
  return (
    <div className="grid gap-md md:grid-cols-2 xl:grid-cols-3">
      <Panel title="Segmented control">
        <SegmentedControl label="Range" value={range} onValueChange={setRange} segments={[{ value: "day", label: "Day" }, { value: "week", label: "Week" }, { value: "month", label: "Month" }]} />
        <div className="flex flex-wrap gap-sm">
          {["In stock", "On sale", "Free delivery"].map((c) => (
            <Chip key={c} label={c} selected={chips.includes(c)} onSelectedChange={(on) => setChips((s) => (on ? [...s, c] : s.filter((x) => x !== c)))} />
          ))}
        </div>
      </Panel>
      <Panel title="Status without colour">
        <Notice status="error" title="Payment failed" message="Your bank declined the charge. Try another card." />
        <div className="flex flex-wrap gap-sm">
          <Tag label="Delivered" status="success" />
          <Tag label="Delayed" status="warning" />
          <Tag label="Failed" status="error" />
        </div>
      </Panel>
      <Panel title="Actions" className="relative overflow-hidden">
        <ToastProvider>
          <div className="flex flex-wrap gap-sm">
            <Button label="Continue" trailingIcon="forward" />
            <Button label="Save draft" variant="secondary" />
            <Button label="Delete" variant="destructive" />
            <ToastButton />
          </div>
          <div className="flex items-center justify-between">
            <span className="text-body-large">Guests</span>
            <QuantityStepper value={q} onValueChange={setQ} min={1} max={8} semanticLabel="Guests" />
          </div>
        </ToastProvider>
      </Panel>
      <Panel title="Fields">
        <TextField label="Email" prefixIcon="mail" defaultValue="alex@example" error="Enter an email address like name@example.com." />
        <Switch label="Notifications" description="Order updates and messages" checked={n} onCheckedChange={setN} />
      </Panel>
      <Panel title="Tickets & passes">
        <Pass status="Confirmed" title="Design conference" details={[["calendar", "Jan 5, 09:00"], ["location", "Hall B, Level 2"]]} code="DC-2027" />
      </Panel>
      <Panel title="Reviews">
        <RatingSummary average={4.6} count={1204} distribution={[0.72, 0.17, 0.06, 0.03, 0.02]} />
      </Panel>
      <Panel title="Messaging">
        <div>
          <ChatBubble text="Is the black one still available?" author="Alex Kim" time="09:41" />
          <ChatBubble text="Yes — I can hold it until Friday." mine time="09:42" status="read" />
        </div>
      </Panel>
      <Panel title="Flows">
        <StepIndicator steps={["Cart", "Delivery", "Payment", "Review"]} current={2} />
        <Button label="Pay now" size="large" expand />
      </Panel>
      <Panel title="Navigation island" className="bg-canvas">
        <BottomNav
          className="px-0 pb-0"
          value={nav}
          onValueChange={setNav}
          destinations={[
            { icon: "home", label: "Home" },
            { icon: "search", label: "Search" },
            { icon: "cart", label: "Cart", badgeCount: 2 },
            { icon: "person", label: "Account" },
          ]}
        />
      </Panel>
    </div>
  );
}
