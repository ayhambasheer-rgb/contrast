"use client";

import * as React from "react";
import {
  ActionFooter,
  Avatar,
  BottomNav,
  BottomSheet,
  Button,
  Card,
  Carousel,
  ChatBubble,
  ChatComposer,
  Checkbox,
  Chip,
  ContrastLogo,
  ContrastMark,
  DateField,
  Divider,
  EmptyState,
  IconButton,
  Icon,
  ActionBar,
  CartLine,
  ChatNote,
  DetailPage,
  FactsGrid,
  FavoriteButton,
  OptionChip,
  OptionTile,
  PromoCodeField,
  QuickReplies,
  SummaryRow,
  KeyValueCard,
  ListTile,
  Notice,
  PageDots,
  Pagination,
  Pass,
  Price,
  RadioGroup,
  Rating,
  RatingSummary,
  ReviewCard,
  SearchField,
  SectionHeader,
  SegmentedControl,
  Skeleton,
  StepIndicator,
  Switch,
  TabBar,
  Tag,
  TextField,
  TopBar,
  TopBarHome,
  TypingIndicator,
  useToast,
  type Destination,
} from "@/components/contrast";
import { PatternPreview, PhoneScreen } from "./phone-frame";

const dests: Destination[] = [
  { icon: "home", label: "Home" },
  { icon: "search", label: "Search" },
  { icon: "cart", label: "Cart", badgeCount: 2 },
  { icon: "person", label: "Account" },
];

/** Scrolling body with room for the floating island. */
function Body({ children, island, className = "" }: { children: React.ReactNode; island?: boolean; className?: string }) {
  return <div className={`scrollbar-none min-h-0 flex-1 overflow-y-auto px-lg ${island ? "pb-[112px]" : "pb-xl"} ${className}`}>{children}</div>;
}

function Island({ value = 0 }: { value?: number }) {
  const [i, setI] = React.useState(value);
  return <BottomNav destinations={dests} value={i} onValueChange={setI} className="absolute inset-x-0 bottom-0 z-20" />;
}

const Media = ({ h = 120, label, dark = true }: { h?: number; label?: string; dark?: boolean }) => (
  <div
    className={`flex w-full items-end p-md ${dark ? "bg-surface-inverse text-on-surface-inverse" : "bg-surface-selected text-text-secondary"}`}
    style={{ height: h, backgroundImage: "repeating-linear-gradient(135deg, transparent 0 14px, color-mix(in srgb, currentColor 9%, transparent) 14px 15px)" }}
  >
    {label && <span className="text-label-small uppercase tracking-[1px] opacity-80">{label}</span>}
  </div>
);

/* ── Home ── */
function HomeScreen() {
  const products = [
    ["Linen overshirt", "49.00", "69.00", 4.6],
    ["Canvas tote", "19.00", undefined, 4.8],
    ["Wool beanie", "24.00", undefined, 4.4],
    ["Leather belt", "39.00", "45.00", 4.7],
  ] as const;
  return (
    <>
      <TopBarHome mark={<ContrastLogo height={24} />} />
      <Body island>
        <Carousel
          count={3}
          height={180}
          renderItem={(i) => (
            <div className="flex h-full flex-col justify-end gap-xxs bg-surface-inverse p-lg pb-xxxl text-on-surface-inverse">
              <span className="text-headline-small">{["New season", "Free delivery", "Members save 10%"][i]}</span>
              <span className="text-body-medium opacity-90">{["Quiet essentials in black and white", "On every order this week", "Join in one tap"][i]}</span>
            </div>
          )}
        />
        <div className="mt-md flex gap-sm overflow-x-auto scrollbar-none">
          {["All", "Shirts", "Bags", "Shoes", "Hats"].map((c, i) => (
            <Chip key={c} label={c} kind="choice" selected={i === 0} />
          ))}
        </div>
        <SectionHeader title="New arrivals" actionLabel="See all" onAction={() => {}} className="mt-lg" />
        <div className="mt-xs grid grid-cols-2 gap-md">
          {products.map(([n, p, o, r]) => (
            <Card key={n} padding="md" media={<Media h={110} />} onClick={() => {}} semanticLabel={n}>
              <p className="truncate text-title-small">{n}</p>
              <div className="mt-xxs flex flex-col items-start gap-xxs">
                <Price amount={p} original={o} />
                <Rating value={r} />
              </div>
            </Card>
          ))}
        </div>
      </Body>
      <Island />
    </>
  );
}

/* ── List with search & filters ── */
function ListScreen() {
  const all = [
    ["Order #1042", "3 items · Jan 5", "Delivered"],
    ["Order #1041", "1 item · Jan 4", "Shipped"],
    ["Order #1039", "5 items · Jan 2", "Processing"],
    ["Order #1033", "2 items · Dec 28", "Delivered"],
    ["Order #1030", "1 item · Dec 22", "Cancelled"],
    ["Order #1027", "4 items · Dec 19", "Delivered"],
  ];
  const [q, setQ] = React.useState("");
  const [f, setF] = React.useState<string[]>([]);
  const [page, setPage] = React.useState(1);
  const list = all.filter((o) => o[0].toLowerCase().includes(q.toLowerCase()) && (f.length === 0 || f.includes(o[2])));
  return (
    <>
      <TopBar title="Orders" onBack={() => {}} actions={[{ icon: "sort", label: "Sort" }]} />
      <Body island>
        <SearchField hint="Search orders" value={q} onChange={setQ} />
        <div className="mt-md flex flex-wrap gap-sm">
          {["Delivered", "Shipped", "Processing"].map((s) => (
            <Chip key={s} label={s} selected={f.includes(s)} onSelectedChange={(on) => setF((x) => (on ? [...x, s] : x.filter((y) => y !== s)))} />
          ))}
        </div>
        <p className="mt-lg text-body-small text-text-secondary" aria-live="polite">
          {list.length} {list.length === 1 ? "order" : "orders"}
        </p>
        {list.length ? (
          <div className="mt-sm overflow-hidden rounded-card border border-border-subtle on-surface bg-surface">
            {list.map(([t, s, st], i) => (
              <React.Fragment key={t}>
                {i > 0 && <Divider indent={68} />}
                <ListTile
                  leadingIcon="ticket"
                  title={t}
                  subtitle={s}
                  trailing={<Tag label={st} variant={st === "Delivered" ? "strong" : st === "Cancelled" ? "outline" : "neutral"} />}
                  onClick={() => {}}
                />
              </React.Fragment>
            ))}
          </div>
        ) : (
          <EmptyState kind="noResults" title={`No orders match “${q}”`} message="Check the spelling or clear the filters." actionLabel="Clear filters" onAction={() => { setQ(""); setF([]); }} className="mt-sm" />
        )}
        <Pagination page={page} pageCount={4} onPageChange={setPage} className="mt-lg justify-center" />
      </Body>
      <Island value={1} />
    </>
  );
}

/* ── Detail ── */
function DetailScreen() {
  const [tab, setTab] = React.useState("details");
  const [saved, setSaved] = React.useState(false);
  const [size, setSize] = React.useState("M");
  const toast = useToast();
  return (
    <DetailPage
      className="flex-1 -mt-[44px]"
      mediaHeight={320}
      media={<Media h={320} label="Linen overshirt" />}
      onBack={() => {}}
      actions={(onImage) => (
        <>
          <IconButton icon="share" semanticLabel="Share" variant="surface" onImage={onImage} noTooltip />
          <FavoriteButton selected={saved} onImage={onImage} onSelectedChange={(v) => { setSaved(v); toast.show({ message: v ? "Saved to favourites" : "Removed from favourites" }); }} />
        </>
      )}
      floatingBar={<ActionBar price="49.00" original="69.00" actionLabel="Add to cart" onAction={() => toast.show({ message: "Added to cart", status: "success", actionLabel: "View" })} />}
    >
      <h1 className="text-headline-small">Linen overshirt</h1>
      <Rating value={4.6} count={1204} className="mt-xxs" />
      <div role="radiogroup" aria-label="Size" className="mt-lg flex flex-wrap gap-sm">
        {["S", "M", "L", "XL"].map((x) => (
          <OptionChip key={x} label={x} selected={size === x} onSelect={() => setSize(x)} available={x !== "XL"} />
        ))}
      </div>
      <SegmentedControl
        label="Section"
        className="mt-lg"
        value={tab}
        onValueChange={setTab}
        segments={[{ value: "details", label: "Details" }, { value: "reviews", label: "Reviews" }, { value: "shipping", label: "Shipping" }]}
      />
      {tab === "details" && (
        <div className="mt-md">
          <p className="text-body-medium text-text-secondary">A relaxed overshirt in washed linen. Heavy enough to wear as a jacket, light enough for summer evenings.</p>
          <FactsGrid
            className="mt-lg"
            facts={[
              { icon: "check", value: "Linen", label: "Material" },
              { icon: "person", value: "Relaxed", label: "Fit" },
              { icon: "refresh", value: "30°", label: "Wash" },
            ]}
          />
        </div>
      )}
      {tab === "reviews" && (
        <div className="mt-md flex flex-col gap-md">
          <RatingSummary average={4.6} count={1204} distribution={[0.72, 0.17, 0.06, 0.03, 0.02]} />
          <ReviewCard name="Noor Hassan" date="Jan 3" rating={5} text="Arrived on time and exactly as described. The fabric is heavier than I expected, in a good way — it keeps its shape after washing." />
        </div>
      )}
      {tab === "shipping" && (
        <div className="mt-md flex flex-col gap-md">
          <Notice status="info" message="Order by 18:00 for delivery tomorrow." />
          <Card>
            <SummaryRow label="Standard" value="Free" caption="3–5 days" />
            <SummaryRow label="Express" value="9.00" caption="Tomorrow" />
          </Card>
        </div>
      )}
    </DetailPage>
  );
}

/* ── Form with validation ── */
function FormScreen() {
  const [submitted, setSubmitted] = React.useState(false);
  const [name, setName] = React.useState("");
  const [email, setEmail] = React.useState("alex@example");
  const [agree, setAgree] = React.useState<boolean | "indeterminate">(false);
  const [speed, setSpeed] = React.useState("standard");
  const errs = {
    name: submitted && !name.trim() ? "Enter your full name." : undefined,
    email: submitted && !/^\S+@\S+\.\S+$/.test(email) ? "Enter an email address like name@example.com." : undefined,
    agree: submitted && agree !== true ? "Accept the terms to continue." : undefined,
  };
  const count = Object.values(errs).filter(Boolean).length;
  return (
    <>
      <TopBar title="Delivery" onBack={() => {}} />
      <Body>
        <StepIndicator steps={["Cart", "Delivery", "Payment", "Review"]} current={1} />
        {submitted && count > 0 && <Notice status="error" title={`Fix ${count} ${count === 1 ? "field" : "fields"} to continue`} message="The fields are marked below." className="mt-lg" />}
        <form
          className="mt-lg flex flex-col gap-lg"
          noValidate
          onSubmit={(e) => {
            e.preventDefault();
            setSubmitted(true);
          }}
        >
          <TextField label="Full name" hint="As on your ID" value={name} onChange={(e) => setName(e.target.value)} error={errs.name} autoComplete="name" />
          <TextField label="Email" prefixIcon="mail" value={email} onChange={(e) => setEmail(e.target.value)} error={errs.email} helper="We send the receipt here." type="email" autoComplete="email" />
          <TextField label="Company" optional />
          <DateField label="Delivery date" value={new Date(2027, 0, 6)} helper="We deliver Monday to Saturday." />
          <RadioGroup
            label="Speed"
            value={speed}
            onValueChange={setSpeed}
            options={[
              { value: "standard", label: "Standard", description: "3–5 days · Free" },
              { value: "express", label: "Express", description: "Tomorrow · 9.00" },
            ]}
          />
          <Checkbox label="I accept the terms" checked={agree} onCheckedChange={setAgree} error={errs.agree} />
          <Button type="submit" label="Continue to payment" expand trailingIcon="forward" />
        </form>
      </Body>
    </>
  );
}

/* ── Settings ── */
function SettingsScreen() {
  const [n, setN] = React.useState(true);
  const [e, setE] = React.useState(false);
  const [theme, setTheme] = React.useState("system");
  const group = "overflow-hidden rounded-card border border-border-subtle on-surface bg-surface";
  return (
    <>
      <TopBar title="Settings" onBack={() => {}} />
      <Body>
        <div className="flex items-center gap-md py-md">
          <Avatar name="Alex Kim" size={56} />
          <div>
            <p className="text-title-medium">Alex Kim</p>
            <p className="text-body-medium text-text-secondary">alex@example.com</p>
          </div>
        </div>
        <SectionHeader title="Notifications" level={3} className="mt-sm" />
        <div className={`${group} px-lg`}>
          <Switch label="Push notifications" description="Orders and messages" checked={n} onCheckedChange={setN} />
          <Divider />
          <Switch label="Email offers" checked={e} onCheckedChange={setE} />
        </div>
        <SectionHeader title="Appearance" level={3} className="mt-lg" />
        <SegmentedControl label="Theme" value={theme} onValueChange={setTheme} segments={[{ value: "light", label: "Light" }, { value: "dark", label: "Dark" }, { value: "system", label: "System" }]} />
        <SectionHeader title="Account" level={3} className="mt-lg" />
        <div className={group}>
          <ListTile leadingIcon="language" title="Language" trailing="English" showChevron onClick={() => {}} />
          <Divider indent={68} />
          <ListTile leadingIcon="card" title="Payment methods" showChevron onClick={() => {}} />
          <Divider indent={68} />
          <ListTile leadingIcon="lock" title="Privacy" showChevron onClick={() => {}} />
          <Divider indent={68} />
          <ListTile leadingIcon="help" title="Help" showChevron onClick={() => {}} />
        </div>
        <div className={`${group} mt-lg`}>
          <ListTile leadingIcon="logout" title="Sign out" destructive onClick={() => {}} />
        </div>
      </Body>
    </>
  );
}

/* ── Checkout ── */
function CheckoutScreen() {
  const [qty, setQty] = React.useState(1);
  const [speed, setSpeed] = React.useState("standard");
  const [paying, setPaying] = React.useState(false);
  const toast = useToast();
  const [tote, setTote] = React.useState(1);
  const [code, setCode] = React.useState<string>();
  const [refused, setRefused] = React.useState(false);
  const items = 49 * qty + 19 * tote;
  const off = code ? items * 0.1 : 0;
  const total = (items - off + (speed === "express" ? 9 : 0)).toFixed(2);
  return (
    <>
      <TopBar title="Checkout" onBack={() => {}} />
      <Body>
        <Card padding="none">
          <div className="px-lg">
            <CartLine image={<Media h={72} />} title="Linen overshirt" variant="Medium, black" price={(49 * qty).toFixed(2)} quantity={qty} onQuantityChange={setQty} onRemove={() => setQty(0)} className={qty ? undefined : "hidden"} />
            {qty > 0 && tote > 0 && <Divider />}
            <CartLine image={<Media h={72} />} title="Canvas tote" variant="Natural" price={(19 * tote).toFixed(2)} quantity={tote} onQuantityChange={setTote} onRemove={() => setTote(0)} className={tote ? undefined : "hidden"} />
            {qty + tote === 0 && <p className="py-lg text-body-medium text-text-secondary">Your cart is empty.</p>}
          </div>
        </Card>
        <PromoCodeField
          className="mt-lg"
          applied={code}
          appliedSummary="10% off your order"
          error={refused ? "This code has expired. Try HELLO10." : undefined}
          onChange={() => setRefused(false)}
          onApply={(c) => (c.trim().toUpperCase() === "HELLO10" ? setCode("HELLO10") : setRefused(true))}
          onRemove={() => setCode(undefined)}
        />
        <SectionHeader title="Delivery" level={3} className="mt-lg" />
        <div role="radiogroup" aria-label="Delivery" className="mt-xs flex flex-col gap-sm">
          <OptionTile title="Standard" subtitle="3–5 days" trailing={<Price amount="Free" />} selected={speed === "standard"} onSelect={() => setSpeed("standard")} />
          <OptionTile title="Express" subtitle="Tomorrow" trailing={<Price amount="9.00" />} selected={speed === "express"} onSelect={() => setSpeed("express")} />
        </div>
        <Card className="mt-lg">
          <SummaryRow label="Items" value={items.toFixed(2)} />
          {code && <SummaryRow label="Promo code" value={`−${off.toFixed(2)}`} caption={code} />}
          <SummaryRow label="Delivery" value={speed === "express" ? "9.00" : "Free"} />
          <Divider className="my-sm" />
          <SummaryRow label="Total" value={total} emphasized />
        </Card>
      </Body>
      <ActionFooter
        total={total}
        actionLabel="Pay now"
        loading={paying}
        onAction={() => {
          setPaying(true);
          setTimeout(() => {
            setPaying(false);
            toast.show({ message: "Payment complete", status: "success" });
          }, 1400);
        }}
      />
    </>
  );
}

/* ── Sign in ── */
function SignInScreen() {
  const [show, setShow] = React.useState(false);
  return (
    <Body className="flex flex-col justify-center pt-xxl">
      <ContrastMark size={48} />
      <h1 className="mt-xl text-headline-medium">Welcome back</h1>
      <p className="mt-xs text-body-large text-text-secondary">Sign in to see your orders and saved items.</p>
      <form className="mt-xl flex flex-col gap-lg" onSubmit={(e) => { e.preventDefault(); setShow(true); }}>
        <TextField label="Email" hint="name@example.com" prefixIcon="mail" type="email" autoComplete="email" />
        <TextField label="Password" obscure prefixIcon="lock" autoComplete="current-password" />
        <Button label="Forgot password?" variant="tertiary" className="-ms-md -mt-sm self-start" />
        <Button type="submit" label="Sign in" expand loading={show} />
      </form>
      <Divider label="or" className="my-xl" />
      <Button label="Continue with email link" variant="secondary" expand icon="mail" />
      <p className="mt-xl text-center text-body-medium text-text-secondary">
        New here? <button type="button" className="font-semibold text-text-primary underline underline-offset-4">Create an account</button>
      </p>
    </Body>
  );
}

/* ── Onboarding ── */
function OnboardingScreen() {
  const steps = [
    ["palette", "Quiet by design", "Black, white and grey. Your content is the colour."],
    ["check", "Clear at a glance", "The chosen one is outlined. Errors always say what to fix."],
    ["language", "For everyone", "Large text, screen readers and right-to-left — built in."],
  ] as const;
  const [i, setI] = React.useState(0);
  return (
    <div className="flex flex-1 flex-col px-lg pb-xl">
      <div className="flex justify-end">
        <Button label="Skip" variant="tertiary" />
      </div>
      <div className="flex flex-1 flex-col items-center justify-center text-center">
        <div className="flex size-[200px] items-center justify-center rounded-full bg-surface-inverse text-on-surface-inverse">
          <Icon name={steps[i][0]} size={48} />
        </div>
        <h1 className="mt-xxl text-display-small" aria-live="polite">{steps[i][1]}</h1>
        <p className="mt-md max-w-[300px] text-body-large text-text-secondary">{steps[i][2]}</p>
      </div>
      <div className="flex flex-col items-center gap-lg">
        <PageDots count={3} index={i} onSelect={setI} semanticLabel="Step" />
        <Button label={i === 2 ? "Get started" : "Continue"} expand trailingIcon={i === 2 ? undefined : "forward"} onClick={() => setI((x) => Math.min(2, x + 1))} />
      </div>
    </div>
  );
}

/* ── Search results ── */
function SearchScreen() {
  const [recent, setRecent] = React.useState(["linen", "tote", "black shirt"]);
  const [sort, setSort] = React.useState("relevance");
  const [open, setOpen] = React.useState(false);
  return (
    <>
      <div className="flex items-center gap-xs px-xs pt-xs">
        <IconButton icon="back" semanticLabel="Back" noTooltip />
        <SearchField hint="Search products" defaultValue="linen" className="me-md w-auto min-w-0 flex-1" />
      </div>
      <Body className="pt-md">
        <div className="flex flex-wrap gap-sm">
          {recent.map((r) => (
            <Chip key={r} label={r} kind="input" icon="time" onDelete={() => setRecent((x) => x.filter((y) => y !== r))} />
          ))}
        </div>
        <div className="mt-lg flex items-center justify-between">
          <p className="text-body-small text-text-secondary">24 results for “linen”</p>
          <BottomSheet
            open={open}
            onOpenChange={setOpen}
            trigger={<Button label="Sort" icon="sort" variant="secondary" size="small" />}
            title="Sort by"
            actions={<Button label="Apply" expand onClick={() => setOpen(false)} />}
          >
            <RadioGroup value={sort} onValueChange={setSort} options={[{ value: "relevance", label: "Relevance" }, { value: "new", label: "Newest" }, { value: "low", label: "Price: low to high" }]} />
          </BottomSheet>
        </div>
        <div className="mt-sm flex flex-col gap-md">
          {[
            ["Linen overshirt", "49.00", "Bestseller"],
            ["Linen trousers", "59.00", "New"],
            ["Linen scarf", "22.00", undefined],
          ].map(([n, p, t]) => (
            <Card key={n} padding="md" onClick={() => {}} semanticLabel={n}>
              <div className="flex gap-md">
                <div className="size-[88px] shrink-0 overflow-hidden rounded-md">
                  <Media h={88} />
                </div>
                <div className="flex min-w-0 flex-1 flex-col items-start gap-xxs">
                  {t && <Tag label={t} variant={t === "New" ? "strong" : "neutral"} />}
                  <p className="text-title-small">{n}</p>
                  <Price amount={p!} />
                  <Rating value={4.5} count={312} />
                </div>
              </div>
            </Card>
          ))}
        </div>
      </Body>
    </>
  );
}

/* ── Profile ── */
function ProfileScreen() {
  const [tab, setTab] = React.useState(0);
  return (
    <>
      <TopBar title="" actions={[{ icon: "settings", label: "Settings" }]} />
      <Body island>
        <div className="flex flex-col items-center text-center">
          <Avatar name="Noor Hassan" size={96} />
          <h1 className="mt-md text-headline-small">Noor Hassan</h1>
          <p className="text-body-medium text-text-secondary">Member since 2024</p>
          <div className="mt-md flex gap-sm">
            <Tag label="Gold member" variant="strong" icon="star" />
            <Tag label="Dubai" icon="location" variant="outline" />
          </div>
        </div>
        <TabBar labels={["Passes", "Orders", "Saved"]} value={tab} onValueChange={setTab} className="-mx-lg mt-lg" />
        <div className="mt-md flex flex-col gap-md">
          {tab === 0 && (
            <>
              <Pass status="Confirmed" title="Design conference" details={[["calendar", "Jan 5, 09:00"], ["location", "Hall B, Level 2"]]} code="DC-2027" />
              <KeyValueCard title="Membership" rows={[["Points", "2,480"], ["Tier", "Gold"], ["Renews", "Mar 1, 2027"]]} />
            </>
          )}
          {tab === 1 && <KeyValueCard title="Last order" rows={[["Order", "#1042"], ["Status", "Delivered"], ["Total", "120.00"]]} />}
          {tab === 2 && <EmptyState title="Nothing saved yet" message="Tap the heart on anything you like." actionLabel="Browse" onAction={() => {}} />}
        </div>
      </Body>
      <Island value={3} />
    </>
  );
}

/* ── Chat ── */
function ChatScreen() {
  const [msgs, setMsgs] = React.useState<{ text: string; mine?: boolean; time: string; author?: string; grouped?: boolean }[]>([
    { text: "Hi! Is the blue one still available?", author: "Alex Kim", time: "09:41" },
    { text: "Sorry — the black, I mean.", author: "Alex Kim", time: "09:41", grouped: true },
    { text: "Yes — I can hold it for you until Friday.", mine: true, time: "09:42" },
    { text: "Perfect. Can I pick it up after 6?", author: "Alex Kim", time: "09:43" },
    { text: "Of course. We close at 9.", mine: true, time: "09:44" },
  ]);
  const send = (text: string) => setMsgs((x) => [...x, { text, mine: true, time: "09:45" }]);
  return (
    <>
      <TopBar
        onBack={() => {}}
        leading={
          <div className="flex min-w-0 items-center gap-sm">
            <IconButton icon="back" semanticLabel="Back" variant="surface" noTooltip />
            <Avatar name="Alex Kim" size={32} />
            <div className="min-w-0">
              <p className="truncate text-title-small">Alex Kim</p>
              <p className="text-body-small text-text-secondary">Online</p>
            </div>
          </div>
        }
        actions={[{ icon: "phone", label: "Call" }]}
      />
      <Body className="flex flex-col justify-end pt-md">
        <ChatNote text="Today" />
        {msgs.map((m, i) => (
          <ChatBubble key={i} {...m} status={m.mine ? (i === msgs.length - 1 ? "sent" : "read") : undefined} />
        ))}
        <TypingIndicator label="Alex is typing…" className="mt-sm" />
        <QuickReplies options={["On my way", "See you then", "Call me"]} onSelect={send} className="mt-md" />
      </Body>
      <ChatComposer docked className="rounded-b-[38px] pb-xl" onAttach={() => {}} onSend={send} />
    </>
  );
}

/* ── Empty, error & offline ── */
function StatesScreen() {
  const [s, setS] = React.useState("loading");
  return (
    <>
      <TopBar title="Orders" onBack={() => {}} />
      <div className="px-lg pb-md">
        <SegmentedControl
          label="State"
          value={s}
          onValueChange={setS}
          segments={[{ value: "loading", label: "Loading" }, { value: "empty", label: "Empty" }, { value: "error", label: "Error" }, { value: "offline", label: "Offline" }]}
        />
      </div>
      <Body island>
        {s === "loading" && (
          <div className="flex flex-col gap-md" aria-busy="true" aria-label="Loading orders">
            {Array.from({ length: 6 }, (_, i) => (
              <div key={i} className="flex items-center gap-md rounded-card border border-border-subtle on-surface bg-surface p-lg">
                <Skeleton circle height={40} />
                <div className="flex flex-1 flex-col gap-sm">
                  <Skeleton width="60%" />
                  <Skeleton width="35%" height={12} />
                </div>
              </div>
            ))}
          </div>
        )}
        {s === "empty" && <EmptyState title="No orders yet" message="When you buy something it shows up here." actionLabel="Start shopping" onAction={() => {}} />}
        {s === "error" && <EmptyState kind="error" title="Something went wrong" message="We could not load your orders. Nothing was lost." actionLabel="Retry" onAction={() => setS("loading")} />}
        {s === "offline" && (
          <>
            <Notice status="warning" title="You are offline" message="Showing orders saved on this device. Changes sync when you reconnect." />
            <div className="mt-md overflow-hidden rounded-card border border-border-subtle on-surface bg-surface">
              <ListTile leadingIcon="ticket" title="Order #1042" subtitle="Saved Jan 5" trailing={<Tag label="Delivered" variant="strong" />} />
              <Divider indent={68} />
              <ListTile leadingIcon="ticket" title="Order #1041" subtitle="Saved Jan 4" trailing={<Tag label="Shipped" />} />
            </div>
            <EmptyState kind="offline" title="Can’t load newer orders" message="Check your connection and try again." actionLabel="Retry" onAction={() => setS("loading")} className="mt-md" />
          </>
        )}
      </Body>
      <Island value={2} />
    </>
  );
}

export const screens: Record<string, () => React.ReactNode> = {
  home: () => <HomeScreen />,
  list: () => <ListScreen />,
  detail: () => <DetailScreen />,
  form: () => <FormScreen />,
  settings: () => <SettingsScreen />,
  checkout: () => <CheckoutScreen />,
  "sign-in": () => <SignInScreen />,
  onboarding: () => <OnboardingScreen />,
  search: () => <SearchScreen />,
  profile: () => <ProfileScreen />,
  chat: () => <ChatScreen />,
  states: () => <StatesScreen />,
};

/** Client entry: renders a pattern by slug inside the interactive phone preview. */
export function PatternScreen({ slug, name }: { slug: string; name: string }) {
  const render = screens[slug];
  return <PatternPreview render={render} name={name} />;
}

/** A static thumbnail of a pattern (pattern index cards). */
export function PatternThumb({ slug }: { slug: string }) {
  return (
    <div className="h-[290px] w-[137px] overflow-hidden" inert>
      <div className="w-[413px] origin-top-left scale-[0.332] rtl:origin-top-right">
        <PhoneScreen theme="light" dir="ltr">{screens[slug]()}</PhoneScreen>
      </div>
    </div>
  );
}
