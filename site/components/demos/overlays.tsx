"use client";

import * as React from "react";
import {
  Button,
  IconButton,
  Notice,
  ToastProvider,
  ToastView,
  useToast,
  Dialog,
  DialogClose,
  BottomSheet,
  Sheet,
  RadioGroup,
  ResultHeader,
  ActionFooter,
  ProgressBar,
  Spinner,
  Skeleton,
  EmptyState,
  Tooltip,
  Icon,
  TopBar,
  TopBarHome,
  FrostedHeader,
  TabBar,
  BottomNav,
  NavigationRail,
  Menu,
  Pagination,
  StepIndicator,
  ListTile,
  Divider,
  ContrastMark,
  TextField,
  Chip,
  type Destination,
} from "@/components/contrast";

const Row = ({ children }: { children: React.ReactNode }) => <div className="flex flex-wrap items-center justify-center gap-md">{children}</div>;

function NoticeDemo() {
  const [shown, setShown] = React.useState(true);
  return (
    <div className="flex w-full flex-col gap-md">
      <Notice status="info" message="Deliveries may take a day longer this week." />
      <Notice status="success" message="Your address was saved." />
      <Notice status="warning" title="Card expires soon" message="Update it before Jan 31 to keep your subscription." actionLabel="Update card" onAction={() => {}} />
      {shown ? (
        <Notice status="error" title="Payment failed" message="Your bank declined the charge. Try another card." onDismiss={() => setShown(false)} />
      ) : (
        <Button label="Show the error again" variant="tertiary" onClick={() => setShown(true)} />
      )}
    </div>
  );
}

function ToastButtons() {
  const toast = useToast();
  return (
    <Row>
      <Button label="Save address" variant="secondary" onClick={() => toast.show({ message: "Address saved", status: "success" })} />
      <Button label="Remove item" variant="secondary" onClick={() => toast.show({ message: "Item removed", actionLabel: "Undo", onAction: () => toast.show({ message: "Item restored" }) })} />
    </Row>
  );
}

function ToastDemo() {
  return (
    <div className="relative flex min-h-[220px] w-full items-start justify-center pt-lg">
      <ToastProvider>
        <ToastButtons />
      </ToastProvider>
    </div>
  );
}

function DialogDemo() {
  const [result, setResult] = React.useState<string | null>(null);
  return (
    <div className="flex flex-col items-center gap-md">
      <Row>
        <Dialog
          trigger={<Button label="Send order" />}
          title="Send the order?"
          message="We charge your card when the order ships."
          actions={
            <>
              <DialogClose asChild>
                <Button label="Cancel" variant="tertiary" onClick={() => setResult("Cancelled")} />
              </DialogClose>
              <DialogClose asChild>
                <Button label="Send order" size="medium" onClick={() => setResult("Order sent")} />
              </DialogClose>
            </>
          }
        />
        <Dialog
          trigger={<Button label="Delete address" variant="destructive" />}
          title="Delete this address?"
          message="You can add it again later."
          actions={
            <>
              <DialogClose asChild>
                <Button label="Cancel" variant="tertiary" onClick={() => setResult("Kept")} />
              </DialogClose>
              <DialogClose asChild>
                <Button label="Delete" variant="destructive" onClick={() => setResult("Deleted")} />
              </DialogClose>
            </>
          }
        />
      </Row>
      <p aria-live="polite" className="min-h-[21px] text-body-small text-text-secondary">
        {result && `Result: ${result}`}
      </p>
    </div>
  );
}

function DialogStatic() {
  return (
    <div className="w-full max-w-[400px] rounded-dialog border border-[var(--border-floating)] bg-surface p-xl shadow-floating">
      <Icon name="lock" size={32} />
      <h3 className="mt-lg text-title-large">Sign in again</h3>
      <p className="mt-sm text-body-medium text-text-secondary">For your security we need you to confirm it is you.</p>
      <div className="mt-xl flex justify-end gap-sm">
        <Button label="Cancel" variant="tertiary" />
        <Button label="Continue" size="medium" />
      </div>
    </div>
  );
}

function SheetDemo() {
  const [sort, setSort] = React.useState("relevance");
  const [open, setOpen] = React.useState(false);
  return (
    <BottomSheet
      open={open}
      onOpenChange={setOpen}
      trigger={<Button label="Sort by" icon="sort" variant="secondary" />}
      title="Sort by"
      actions={<Button label="Apply" expand onClick={() => setOpen(false)} />}
    >
      <RadioGroup
        value={sort}
        onValueChange={setSort}
        options={[
          { value: "relevance", label: "Relevance" },
          { value: "new", label: "Newest" },
          { value: "low", label: "Price: low to high" },
          { value: "high", label: "Price: high to low" },
        ]}
      />
    </BottomSheet>
  );
}

function SheetStatic() {
  const [chips, setChips] = React.useState(["In stock"]);
  return (
    <div className="h-[420px] w-full overflow-hidden rounded-t-dialog">
      <Sheet title="Filters" canvas onClose={() => {}} actions={<Button label="Show 24 results" expand />} className="h-full">
        <div className="flex flex-col gap-lg">
          <TextField label="Max price" hint="Any" />
          <div className="flex flex-wrap gap-sm">
            {["In stock", "On sale", "Free delivery"].map((c) => (
              <Chip key={c} label={c} selected={chips.includes(c)} onSelectedChange={(on) => setChips((s) => (on ? [...s, c] : s.filter((x) => x !== c)))} />
            ))}
          </div>
        </div>
      </Sheet>
    </div>
  );
}

function FooterDemo() {
  const [loading, setLoading] = React.useState(false);
  return (
    <div className="w-full overflow-hidden rounded-card border border-border-subtle">
      <div className="h-[96px] bg-canvas p-lg text-body-medium text-text-secondary">Cart content…</div>
      <ActionFooter
        total="120.00"
        original="140.00"
        actionLabel="Pay now"
        loading={loading}
        secondaryLabel="Keep shopping"
        onSecondary={() => {}}
        onAction={() => {
          setLoading(true);
          setTimeout(() => setLoading(false), 1600);
        }}
      />
    </div>
  );
}

const dests: Destination[] = [
  { icon: "home", label: "Home" },
  { icon: "search", label: "Search" },
  { icon: "cart", label: "Cart", badgeCount: 2 },
  { icon: "person", label: "Account" },
];

function NavDemo({ variant }: { variant: "island" | "docked" }) {
  const [i, setI] = React.useState(0);
  return (
    <div className="mx-auto w-full max-w-[420px] overflow-hidden rounded-card border border-border-subtle bg-canvas">
      <div className="h-[120px] p-lg">
        <p className="text-title-medium">{dests[i].label}</p>
        <p className="text-body-medium text-text-secondary">Content scrolls under the island.</p>
      </div>
      <BottomNav destinations={dests} value={i} onValueChange={setI} variant={variant} />
    </div>
  );
}

function RailDemo() {
  const [i, setI] = React.useState(1);
  return (
    <div className="flex h-[360px] w-full overflow-hidden rounded-card border border-border-subtle bg-canvas">
      <NavigationRail destinations={dests} value={i} onValueChange={setI} leading={<ContrastMark />} />
      <div className="p-xl">
        <p className="text-headline-small">{dests[i].label}</p>
        <p className="mt-xs text-body-medium text-text-secondary">The rail takes over from the bottom navigation at 600px and wider.</p>
      </div>
    </div>
  );
}

function TabsDemo() {
  const [i, setI] = React.useState(0);
  const labels = ["Overview", "Reviews", "Specs", "Q&A", "Shipping", "Returns"];
  return (
    <div className="w-full">
      <TabBar labels={labels} value={i} onValueChange={setI} />
      <div role="tabpanel" className="px-lg py-md text-body-medium text-text-secondary">
        {labels[i]} content.
      </div>
    </div>
  );
}

function SliverDemo() {
  const ref = React.useRef<HTMLDivElement>(null);
  return (
    <div ref={ref} className="relative h-[360px] w-full max-w-[420px] overflow-y-auto rounded-card border border-border-subtle bg-canvas">
      <FrostedHeader title="Orders" onBack={() => {}} revealTitle scrollRoot={ref} actions={[{ icon: "filter", label: "Filter" }]} />
      <h2 className="px-lg pb-md text-headline-medium">Orders</h2>
      <div className="mx-lg overflow-hidden rounded-card border border-border-subtle on-surface bg-surface">
        {Array.from({ length: 10 }, (_, k) => (
          <React.Fragment key={k}>
            {k > 0 && <Divider indent={16} />}
            <ListTile title={`Order #${1042 - k}`} subtitle={k % 3 ? "Delivered" : "On the way"} showChevron onClick={() => {}} />
          </React.Fragment>
        ))}
      </div>
      <div className="h-lg" />
    </div>
  );
}

function PaginationDemo() {
  const [p, setP] = React.useState(1);
  return <Pagination page={p} pageCount={12} onPageChange={setP} />;
}

function StepsDemo() {
  const [s, setS] = React.useState(1);
  const steps = ["Cart", "Delivery", "Payment", "Review"];
  return (
    <div className="flex w-full flex-col gap-lg">
      <StepIndicator steps={steps} current={s} />
      <div className="flex justify-between">
        <Button label="Back" variant="secondary" size="small" disabled={s === 0} onClick={() => setS(s - 1)} />
        <Button label="Next" size="small" disabled={s === steps.length - 1} onClick={() => setS(s + 1)} />
      </div>
    </div>
  );
}

export const overlayDemos: Record<string, () => React.ReactNode> = {
  "notice:status": () => <NoticeDemo />,
  "toast:basic": () => <ToastDemo />,
  "toast:static": () => (
    <div className="flex w-full flex-col items-center gap-md">
      <ToastView message="Saved to favourites" actionLabel="View" />
      <ToastView message="Address saved" status="success" />
      <ToastView message="We could not reach the server. Your changes are kept on this device and sync when you are back online." status="warning" />
    </div>
  ),
  "dialog:confirm": () => <DialogDemo />,
  "dialog:static": () => <DialogStatic />,
  "bottom-sheet:open": () => <SheetDemo />,
  "bottom-sheet:static": () => <SheetStatic />,
  "result-header:basic": () => (
    <div className="grid w-full gap-xxl md:grid-cols-2">
      <ResultHeader title="Payment complete" message="A receipt is on its way to your inbox." reference={["Order number", "#1042"]} />
      <ResultHeader status="error" title="Payment failed" message="Nothing was charged. Try another card." />
    </div>
  ),
  "action-footer:basic": () => <FooterDemo />,
  "progress-bar:basic": () => (
    <div className="flex w-full flex-col gap-xl">
      <ProgressBar value={0.64} label="Uploading 3 of 5" />
      <ProgressBar label="Preparing your files" />
    </div>
  ),
  "spinner:basic": () => (
    <Row>
      <Spinner size={20} />
      <Spinner />
      <Spinner size={32} semanticLabel="Loading orders" />
    </Row>
  ),
  "skeleton:basic": () => (
    <div className="flex w-full flex-col gap-xl">
      {[0, 1].map((k) => (
        <div key={k} className="flex items-center gap-md">
          <Skeleton circle height={40} />
          <div className="flex flex-1 flex-col gap-sm">
            <Skeleton width={160} />
            <Skeleton height={12} />
          </div>
        </div>
      ))}
      <Skeleton height={140} radius={20} />
    </div>
  ),
  "empty-state:kinds": () => (
    <div className="grid w-full gap-lg md:grid-cols-2">
      {(
        [
          ["empty", "No orders yet", "When you buy something it shows up here.", "Start shopping"],
          ["noResults", "No results for “linen”", "Check the spelling or clear the filters.", "Clear filters"],
          ["error", "Something went wrong", "We could not load your orders.", "Retry"],
          ["offline", "You are offline", "Check your connection and try again.", "Retry"],
        ] as const
      ).map(([k, t, m, a]) => (
        <EmptyState key={k} kind={k} title={t} message={m} actionLabel={a} onAction={() => {}} />
      ))}
    </div>
  ),
  "tooltip:basic": () => (
    <Row>
      <Tooltip message="Delivery takes 1–2 days" defaultOpen>
        <button type="button" aria-label="Delivery info" className="state-layer inline-flex size-[48px] items-center justify-center rounded-full">
          <Icon name="info" />
        </button>
      </Tooltip>
      <IconButton icon="share" semanticLabel="Share" />
      <IconButton icon="settings" semanticLabel="Settings" variant="outlined" />
    </Row>
  ),
  "top-bar:title": () => (
    <div className="w-full overflow-hidden rounded-card border border-border-subtle">
      <TopBar
        title="Order #1042"
        onBack={() => {}}
        actions={[{ icon: "share", label: "Share" }]}
        leading={undefined}
      />
      <div className="flex items-center justify-end gap-xs border-t border-border-subtle bg-canvas px-xs py-xs">
        <span className="me-auto ps-md text-label-small uppercase text-text-secondary">With a menu</span>
        <Menu variant="surface" items={[{ label: "Edit", icon: "edit" }, { label: "Delete", destructive: true }]} />
      </div>
    </div>
  ),
  "top-bar:home": () => (
    <div className="w-full overflow-hidden rounded-card border border-border-subtle">
      <TopBarHome />
    </div>
  ),
  "sliver-header:basic": () => <SliverDemo />,
  "tab-bar:basic": () => <TabsDemo />,
  "bottom-nav:island": () => <NavDemo variant="island" />,
  "bottom-nav:docked": () => <NavDemo variant="docked" />,
  "navigation-rail:basic": () => <RailDemo />,
  "menu:basic": () => (
    <Menu
      items={[
        { label: "Edit", icon: "edit" },
        { label: "Share", icon: "share" },
        { label: "Delete", destructive: true },
      ]}
    />
  ),
  "pagination:basic": () => <PaginationDemo />,
  "step-indicator:basic": () => <StepsDemo />,
};
