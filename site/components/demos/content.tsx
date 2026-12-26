"use client";

import * as React from "react";
import {
  Card,
  ListTile,
  Divider,
  SectionHeader,
  Badge,
  Tag,
  Avatar,
  AvatarGroup,
  Table,
  InfoRow,
  KeyValueCard,
  Price,
  Timeline,
  Carousel,
  PageDots,
  Stars,
  Rating,
  RatingSummary,
  ReviewCard,
  Ticket,
  TicketHeader,
  TicketRoute,
  TicketFacts,
  TicketLines,
  TicketCode,
  TicketCodeStack,
  TicketMeta,
  StubTicket,
  Pass,
  PassToday,
  Voucher,
  CodeMark,
  ChatBubble,
  TypingIndicator,
  ChatComposer,
  Icon,
  TextField,
} from "@/components/contrast";

const Row = ({ children }: { children: React.ReactNode }) => <div className="flex flex-wrap items-center justify-center gap-xl">{children}</div>;
const Col = ({ children, gap = "gap-lg" }: { children: React.ReactNode; gap?: string }) => <div className={`flex w-full flex-col ${gap}`}>{children}</div>;

function PlanCards() {
  const [plan, setPlan] = React.useState("pro");
  return (
    <div className="grid w-full gap-lg md:grid-cols-3">
      <Card>
        <p className="text-title-small">Outlined</p>
        <p className="mt-xs text-body-medium text-text-secondary">White, a hairline, 20px corners, no shadow.</p>
      </Card>
      <Card variant="filled">
        <p className="text-title-small">Filled</p>
        <p className="mt-xs text-body-medium text-text-secondary">Quiet grouping; fields inside flip to white.</p>
        <TextField label="Promo code" hint="SAVE20" className="mt-md" />
      </Card>
      <div className="flex flex-col gap-md" role="radiogroup" aria-label="Plan">
        {[
          ["basic", "Basic", "Free"],
          ["pro", "Pro", "12.00 / month"],
        ].map(([id, name, price]) => (
          <Card key={id} selected={plan === id} onClick={() => setPlan(id)} semanticLabel={`${name} plan, ${price}`}>
            <span className="flex items-center justify-between">
              <span className="text-title-small">{name}</span>
              <span className="tabular text-body-medium text-text-secondary">{price}</span>
            </span>
          </Card>
        ))}
      </div>
    </div>
  );
}

const Media = ({ label = "Linen overshirt", h = 160 }: { label?: string; h?: number }) => (
  <div
    className="flex items-end bg-surface-inverse p-lg text-on-surface-inverse"
    style={{ height: h, backgroundImage: "repeating-linear-gradient(135deg, transparent 0 18px, color-mix(in srgb, currentColor 8%, transparent) 18px 19px)" }}
  >
    <span className="text-label-small uppercase tracking-[1px] opacity-80">{label}</span>
  </div>
);

function Orders() {
  const base = [
    { id: "#1042", status: "Delivered", items: 3, total: 120 },
    { id: "#1041", status: "Shipped", items: 1, total: 49 },
    { id: "#1039", status: "Processing", items: 5, total: 212.5 },
    { id: "#1033", status: "Delivered", items: 2, total: 68 },
  ];
  const [sort, setSort] = React.useState<{ i: number; asc: boolean }>({ i: 3, asc: false });
  const [sel, setSel] = React.useState<string[]>(["#1041"]);
  const keys = ["id", "status", "items", "total"] as const;
  const rows = [...base].sort((a, b) => {
    const k = keys[sort.i];
    const r = a[k] > b[k] ? 1 : a[k] < b[k] ? -1 : 0;
    return sort.asc ? r : -r;
  });
  return (
    <Table
      caption="Orders"
      sortColumnIndex={sort.i}
      sortAscending={sort.asc}
      onSort={(i, asc) => setSort({ i, asc })}
      columns={[{ label: "Order" }, { label: "Status" }, { label: "Items", numeric: true }, { label: "Total", numeric: true }]}
      rows={rows.map((o) => ({
        selected: sel.includes(o.id),
        onSelectChange: (v: boolean) => setSel((s) => (v ? [...s, o.id] : s.filter((x) => x !== o.id))),
        cells: [<span key="i" className="font-semibold">{o.id}</span>, <Tag key="s" label={o.status} variant={o.status === "Delivered" ? "strong" : "neutral"} />, o.items, o.total.toFixed(2)],
      }))}
      className="w-full"
    />
  );
}

const slides = [
  ["New season", "Quiet essentials in black and white"],
  ["Free delivery", "On every order this week"],
  ["Members save 10%", "Join in one tap"],
];

function CarouselDemo() {
  return (
    <Carousel
      count={slides.length}
      renderItem={(i) => (
        <div
          className="flex h-full flex-col justify-end gap-xxs bg-surface-inverse p-xl text-on-surface-inverse"
          style={{ backgroundImage: i % 2 ? "radial-gradient(circle at 85% 20%, color-mix(in srgb, currentColor 14%, transparent) 0 64px, transparent 65px)" : undefined }}
        >
          <span className="text-headline-small">{slides[i][0]}</span>
          <span className="text-body-medium opacity-90">{slides[i][1]}</span>
        </div>
      )}
      className="w-full"
    />
  );
}

function Dots() {
  const [i, setI] = React.useState(1);
  return <PageDots count={5} index={i} onSelect={setI} />;
}

function Thread() {
  const [msgs, setMsgs] = React.useState<{ text: string; mine: boolean; time: string }[]>([]);
  return (
    <div className="flex w-full flex-col">
      <ChatBubble text="Hi! Is the blue one still available?" author="Alex Kim" time="09:41" />
      <ChatBubble text="Yes — I can hold it for you until Friday." time="09:42" mine status="read" />
      <ChatBubble text="Perfect, thank you!" author="Alex Kim" time="09:43" grouped />
      {msgs.map((m, i) => (
        <ChatBubble key={i} text={m.text} time={m.time} mine status="sent" />
      ))}
      <TypingIndicator label="Alex is typing…" className="mt-md" />
      <ChatComposer className="mt-lg" onSend={(t) => setMsgs((x) => [...x, { text: t, mine: true, time: "09:44" }])} onAttach={() => {}} />
    </div>
  );
}

function Composer() {
  const [sent, setSent] = React.useState<string[]>([]);
  return (
    <div className="flex w-full flex-col gap-md">
      {sent.map((s, i) => (
        <ChatBubble key={i} text={s} mine time="now" status="sending" />
      ))}
      <ChatComposer onSend={(t) => setSent((x) => [...x, t])} onAttach={() => {}} />
    </div>
  );
}

function ReceiptTicket() {
  return (
    <Ticket
      className="w-full"
      top={
        <div className="flex flex-col gap-xl">
          <TicketHeader status="Confirmed" title="Order #1042" subtitle="Paid with card ending 4242" />
          <TicketRoute from="Warehouse" fromDetail="Mon 09:00" to="Home" toDetail="Tue 18:00" middle="1 day" />
          <TicketFacts facts={[["Items", "3"], ["Placed", "Jan 5"], ["Total", "120.00"]]} />
        </div>
      }
      stub={<TicketCode code="CX-1042-7Q" hint="Show this at pickup" />}
    />
  );
}

export const contentDemos: Record<string, () => React.ReactNode> = {
  "card:variants": () => <PlanCards />,
  "card:media": () => (
    <Card media={<Media />} onClick={() => {}} semanticLabel="Linen overshirt, 49.00, was 69.00">
      <p className="text-title-medium">Linen overshirt</p>
      <div className="mt-xs flex items-center justify-between">
        <Price amount="49.00" original="69.00" />
        <Rating value={4.6} count={1204} />
      </div>
    </Card>
  ),
  "list-tile:basic": () => (
    <div className="w-full overflow-hidden rounded-card border border-border-subtle bg-surface">
      <ListTile leadingIcon="person" title="Account" subtitle="Name, email, phone" showChevron onClick={() => {}} />
      <Divider indent={56} />
      <ListTile leading={<Avatar name="Alex Kim" />} title="Alex Kim" subtitle="Last seen today" trailing="09:41" onClick={() => {}} />
      <Divider indent={56} />
      <ListTile title="English" selected onClick={() => {}} />
      <Divider />
      <ListTile title="Offline maps" subtitle="Not available" disabled leadingIcon="download" />
      <Divider />
      <ListTile leadingIcon="logout" title="Sign out" destructive onClick={() => {}} />
    </div>
  ),
  "divider:basic": () => (
    <Col gap="gap-xl">
      <Divider />
      <div className="rounded-lg bg-surface py-sm">
        <p className="px-lg py-sm text-body-medium">Row</p>
        <Divider indent={16} />
        <p className="px-lg py-sm text-body-medium">Row</p>
      </div>
      <Divider label="or" />
    </Col>
  ),
  "section-header:basic": () => (
    <Col>
      <SectionHeader title="Recent orders" subtitle="Last 30 days" />
      <SectionHeader title="New arrivals" actionLabel="See all" onAction={() => {}} />
    </Col>
  ),
  "badge:basic": () => (
    <Row>
      <Badge count={3} semanticLabel="3 unread messages">
        <Icon name="mail" />
      </Badge>
      <Badge count={120} semanticLabel="120 notifications">
        <Icon name="notifications" />
      </Badge>
      <Badge semanticLabel="New">
        <Avatar name="Sam Lee" />
      </Badge>
      <Badge count={0} show={false} semanticLabel="No items">
        <Icon name="cart" />
      </Badge>
    </Row>
  ),
  "tag:variants": () => (
    <Row>
      <Tag label="Neutral" />
      <Tag label="Outline" variant="outline" />
      <Tag label="Strong" variant="strong" />
      <Tag label="Express" icon="time" />
    </Row>
  ),
  "tag:status": () => (
    <Row>
      <Tag label="Scheduled" status="info" />
      <Tag label="Delivered" status="success" />
      <Tag label="Delayed" status="warning" />
      <Tag label="Failed" status="error" />
    </Row>
  ),
  "avatar:sizes": () => (
    <Row>
      <Avatar name="Alex Kim" size={24} />
      <Avatar name="Alex Kim" size={32} />
      <Avatar name="Alex Kim" />
      <Avatar name="Alex Kim" size={56} />
      <Avatar name="نور حسن" />
    </Row>
  ),
  "avatar-group:basic": () => (
    <Row>
      <AvatarGroup names={["Alex Kim", "Sam Lee", "Noor Hassan"]} />
      <AvatarGroup names={["Alex Kim", "Sam Lee", "Noor Hassan", "Rami Aziz", "Jo Park", "Mia Chen"]} max={4} size={40} />
    </Row>
  ),
  "table:basic": () => <Orders />,
  "info-row:basic": () => (
    <div className="w-full divide-y divide-border-subtle">
      <InfoRow label="Delivery" value="Tue, Jan 6" icon="calendar" />
      <InfoRow label="Address" value="12 Palm St" icon="location" />
      <InfoRow label="Total" value="120.00" emphasize />
    </div>
  ),
  "key-value-card:basic": () => <KeyValueCard className="w-full" title="Order" rows={[["Order number", "#1042"], ["Placed", "Jan 5, 2027"], ["Delivery", "Standard"]]} />,
  "price:basic": () => (
    <Row>
      <Price amount="49.00" />
      <Price amount="49.00" original="69.00" />
      <Price amount="12.00" unit="/ month" />
      <Price amount="1,299.00" large />
    </Row>
  ),
  "timeline:basic": () => (
    <Timeline
      items={[
        { title: "Order placed", time: "Jan 5, 09:12", done: true },
        { title: "Packed", time: "Jan 5, 14:30", done: true },
        { title: "Out for delivery", time: "Jan 6, 08:00", detail: "With courier · 4 stops away" },
        { title: "Delivered", time: "Expected by 18:00" },
      ]}
    />
  ),
  "carousel:basic": () => <CarouselDemo />,
  "page-dots:basic": () => <Dots />,
  "stars:basic": () => (
    <Row>
      <Stars rating={5} />
      <Stars rating={4.6} />
      <Stars rating={2} size={20} />
    </Row>
  ),
  "rating:basic": () => (
    <Row>
      <Rating value={4.6} count={1204} />
      <Rating value={3.9} />
    </Row>
  ),
  "rating-summary:basic": () => <RatingSummary className="w-full" average={4.6} count={1204} distribution={[0.72, 0.17, 0.06, 0.03, 0.02]} />,
  "review-card:basic": () => (
    <Col>
      <ReviewCard
        name="Noor Hassan"
        date="Jan 3"
        rating={5}
        text="Arrived on time and exactly as described. The fabric is heavier than I expected, in a good way — it keeps its shape after washing and the buttons feel solid. I ordered a second one in white."
      />
      <ReviewCard name="Sam Lee" date="Dec 28" rating={4} text="Good fit. Runs slightly large." />
    </Col>
  ),
  "ticket:receipt": () => <ReceiptTicket />,
  "ticket:lines": () => (
    <Ticket
      className="w-full"
      top={<TicketHeader title="Receipt" subtitle="Jan 5, 2027 · 14:32" />}
      stub={<TicketLines lines={[["Linen overshirt", "49.00"], ["Canvas tote", "19.00"], ["Delivery", "4.00"]]} total="72.00" />}
    />
  ),
  "ticket-header:basic": () => (
    <div className="w-full rounded-card border border-border-subtle bg-surface p-xl">
      <TicketHeader status="Confirmed" title="Order #1042" subtitle="Paid with card ending 4242" />
    </div>
  ),
  "ticket-route:basic": () => (
    <div className="w-full rounded-card border border-border-subtle bg-surface p-xl">
      <TicketRoute from="DXB" fromDetail="08:40" to="AMM" toDetail="11:05" middle="3h 25m" />
    </div>
  ),
  "ticket-facts:basic": () => (
    <div className="w-full rounded-card border border-border-subtle bg-surface p-xl">
      <TicketFacts facts={[["Gate", "B12"], ["Seat", "14A"], ["Boards", "08:10"]]} />
    </div>
  ),
  "ticket-lines:basic": () => (
    <div className="w-full rounded-card border border-border-subtle bg-surface p-xl">
      <TicketLines lines={[["Subtotal", "68.00"], ["Delivery", "4.00"]]} total="72.00" />
    </div>
  ),
  "ticket-code:basic": () => (
    <div className="flex w-full flex-col gap-xl rounded-card border border-border-subtle bg-surface p-xl">
      <TicketCode code="CX-1042-7Q" hint="Show this at pickup" />
      <div className="flex items-center justify-between gap-lg">
        <TicketCodeStack code="DC-2027" hint="Gate B" />
        <div className="flex flex-col gap-xs">
          <TicketMeta icon="calendar" text="Jan 5, 09:00" />
          <TicketMeta icon="location" text="Hall B, Level 2" />
        </div>
      </div>
    </div>
  ),
  "stub-ticket:basic": () => (
    <StubTicket
      className="w-full"
      main={
        <div className="flex flex-col gap-sm">
          <h3 className="text-title-large font-bold">Gym membership</h3>
          <TicketMeta icon="calendar" text="Valid to Dec 2027" />
          <TicketMeta icon="person" text="Alex Kim" />
        </div>
      }
      stub={<TicketCodeStack code="GM-88" />}
    />
  ),
  "pass:basic": () => (
    <Pass
      className="w-full"
      status="Confirmed"
      title="Design conference"
      details={[["calendar", "Jan 5, 09:00"], ["location", "Hall B, Level 2"], ["person", "2 people"]]}
      code="DC-2027"
      onClick={() => {}}
      semanticLabel="Design conference pass"
    />
  ),
  "pass:today": () => <PassToday className="w-full" when="Today · in 2 hours" time="09:00" title="Design conference" details={[["location", "Hall B, Level 2"]]} code="DC-2027" hint="Gate B" />,
  "voucher:basic": () => <Voucher className="w-full" amount="20%" title="Off your next order" expiry="Ends Jan 31" code="SAVE20" />,
  "code-mark:basic": () => (
    <Row>
      <CodeMark data="CX-1042-7Q" />
      <CodeMark data="DC-2027" size={56} />
      <CodeMark data="SAVE20" size={96} />
    </Row>
  ),
  "chat-bubble:thread": () => <Thread />,
  "typing-indicator:basic": () => <TypingIndicator label="Alex is typing…" />,
  "chat-composer:basic": () => <Composer />,
};
