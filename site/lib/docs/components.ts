// The component catalogue: one entry per Flutter component (all 88 in
// docs/COMPONENTS.md), with the Dart classes whose API the page documents,
// the GUIDELINES.md section it follows and the previews it shows. Each
// preview's `id` maps to a live React demo in components/demos/.

export type Category =
  | "Actions"
  | "Inputs & selection"
  | "Containers & content"
  | "Reviews"
  | "Tickets & passes"
  | "Messaging"
  | "Feedback & overlays"
  | "Navigation"
  | "Page templates";

export interface DemoSpec {
  id: string;
  title: string;
  description?: string;
  /** The Flutter snippet shown in the "Flutter" tab. */
  code: string;
  /** Preview canvas: "center" (default), "stretch" (full width), "phone" (narrow column). */
  layout?: "center" | "stretch" | "narrow";
}

export interface ComponentDoc {
  slug: string;
  /** Display name. */
  name: string;
  /** The React export in components/contrast. */
  react: string;
  /** Dart classes documented in the API table (first is the main one). */
  dart: string[];
  category: Category;
  /** Heading of the matching section in GUIDELINES.md › Components. */
  guideline?: string;
  demos: DemoSpec[];
}

const d = (id: string, title: string, code: string, extra: Partial<DemoSpec> = {}): DemoSpec => ({ id, title, code: code.trim(), ...extra });

export const components: ComponentDoc[] = [
  /* ── Actions ── */
  {
    slug: "button",
    name: "Button",
    react: "Button",
    dart: ["ContrastButton", "ContrastButtonVariant", "ContrastButtonSize"],
    category: "Actions",
    guideline: "Button",
    demos: [
      d("variants", "Variants", `
ContrastButton(label: 'Primary', onPressed: () {}), // 56
ContrastButton(
  label: 'Secondary', // the quiet fill, 48
  variant: ContrastButtonVariant.secondary,
  onPressed: () {},
),
ContrastButton(
  label: 'Outlined',
  variant: ContrastButtonVariant.outlined,
  onPressed: () {},
),
ContrastButton(
  label: 'Tertiary',
  variant: ContrastButtonVariant.tertiary,
  onPressed: () {},
),
ContrastButton(
  label: 'Delete',
  variant: ContrastButtonVariant.destructive, // 2dp rim, bold, delete icon
  onPressed: confirmDelete,
),`, { description: "One primary per view. Pressing rounds the pill off to 16px corners. Destructive is the quiet pill with a 2px rim, a bold label and an icon — never the filled pill, and always confirmed." }),
      d("sizes", "Sizes", `
ContrastButton(label: 'Small', size: ContrastButtonSize.small, onPressed: () {}),   // 40 (48 target)
ContrastButton(label: 'Medium', size: ContrastButtonSize.medium, onPressed: () {}), // 48
ContrastButton(label: 'Large', onPressed: () {}),                                    // 56`, { description: "The size follows the variant: the primary is 56px, every other variant 48px. Set it only when the layout asks for it." }),
      d("states", "Icon, loading, disabled", `
ContrastButton(
  label: 'Continue',
  trailingIcon: ContrastIcons.forward, // mirrors in RTL
  onPressed: next,
),
ContrastButton(label: 'Save', icon: ContrastIcons.check, onPressed: save),
ContrastButton(label: 'Paying', loading: true, onPressed: pay),
const ContrastButton(label: 'Disabled', onPressed: null),
const ContrastButton(
  label: 'Disabled',
  variant: ContrastButtonVariant.secondary,
  onPressed: null,
),`),
      d("expand", "Full width", `
ContrastButton(
  label: 'Pay now',
  expand: true,
  onPressed: pay,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "icon-button",
    name: "Icon button",
    react: "IconButton",
    dart: ["ContrastIconButton", "ContrastIconButtonVariant"],
    category: "Actions",
    guideline: "Icon button",
    demos: [
      d("variants", "Variants", `
ContrastIconButton(icon: ContrastIcons.share, semanticLabel: 'Share', onPressed: share),
ContrastIconButton(
  icon: ContrastIcons.filter,
  semanticLabel: 'Filter',
  variant: ContrastIconButtonVariant.tonal,
  badge: 2, // how many filters are on
  onPressed: openFilters,
),
ContrastIconButton(
  icon: ContrastIcons.add,
  semanticLabel: 'Add',
  variant: ContrastIconButtonVariant.filled,
  onPressed: add,
),
ContrastIconButton(
  icon: ContrastIcons.edit,
  semanticLabel: 'Edit',
  variant: ContrastIconButtonVariant.outlined,
  onPressed: edit,
),
ContrastIconButton(
  icon: ContrastIcons.back,
  semanticLabel: 'Back',
  variant: ContrastIconButtonVariant.surface, // 40dp disc, 48dp target
  onPressed: () => Navigator.pop(context),
),`),
      d("toggle", "Toggle and disabled", `
ContrastIconButton(
  icon: ContrastIcons.favorite,
  selectedIcon: ContrastIcons.favoriteFilled,
  selected: saved,
  semanticLabel: 'Save',
  onPressed: () => setState(() => saved = !saved),
),
const ContrastIconButton(
  icon: ContrastIcons.delete,
  semanticLabel: 'Delete',
  onPressed: null,
),`),
    ],
  },
  {
    slug: "favorite-button",
    name: "Favorite button",
    react: "FavoriteButton",
    dart: ["ContrastFavoriteButton"],
    category: "Actions",
    guideline: "Icon button",
    demos: [
      d("basic", "Plain and over a photo", `
ContrastFavoriteButton(
  selected: saved,
  onChanged: (v) => setState(() => saved = v),
),
ContrastFavoriteButton(
  selected: saved,
  onImage: true, // a white disc over media
  onChanged: (v) => setState(() => saved = v),
),`, { description: "The heart fills when saved and its spoken name changes with it." }),
    ],
  },
  {
    slug: "action-bar",
    name: "Action bar",
    react: "ActionBar",
    dart: ["ContrastActionBar"],
    category: "Actions",
    guideline: "Action bar & page templates",
    demos: [
      d("price", "Price and arrow", `
Scaffold(
  extendBody: true, // the page scrolls under the floating bar
  body: product,
  bottomNavigationBar: ContrastActionBar(
    price: '49.00',
    original: '69.00',
    actionLabel: 'Add to cart',
    onAction: addToCart,
  ),
)`, { layout: "narrow", description: "The one action of a product or detail page: a floating frosted ink pill." }),
      d("styles", "With a quantity, a label and full width", `
ContrastActionBar(
  price: '49.00',
  quantity: qty, // adds a stepper
  onQuantity: (v) => setState(() => qty = v),
  actionLabel: 'Update cart',
  onAction: update,
),
ContrastActionBar(
  style: ContrastActionBarStyle.label,
  price: '120.00',
  unit: '/ night',
  actionLabel: 'Book',
  onAction: book,
),
ContrastActionBar(
  style: ContrastActionBarStyle.full,
  actionLabel: 'Continue',
  onAction: next,
),`, { layout: "narrow" }),
    ],
  },

  /* ── Inputs & selection ── */
  {
    slug: "text-field",
    name: "Text field",
    react: "TextField",
    dart: ["ContrastTextField", "ContrastFieldError"],
    category: "Inputs & selection",
    guideline: "Text field",
    demos: [
      d("basic", "Label, hint and helper", `
const ContrastTextField(label: 'Full name', hint: 'As on your ID'),
const ContrastTextField(
  label: 'Email',
  hint: 'name@example.com',
  helper: 'We send the receipt here.',
  prefixIcon: ContrastIcons.mail,
  keyboardType: TextInputType.emailAddress,
  autofillHints: [AutofillHints.email],
),`, { layout: "narrow" }),
      d("states", "Error, optional, disabled", `
ContrastTextField(
  label: 'Password',
  obscure: true,
  error: 'Use at least 8 characters, including a number.',
  onChanged: validate,
),
const ContrastTextField(label: 'Company', optional: true),
const ContrastTextField(
  label: 'Account ID',
  initialValue: 'AC-20931',
  enabled: false,
),`, { layout: "narrow" }),
      d("multiline", "Multi-line with counter", `
const ContrastTextField(
  label: 'Note',
  hint: 'Add delivery instructions',
  optional: true,
  maxLines: 4,
  maxLength: 140,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "search-field",
    name: "Search field",
    react: "SearchField",
    dart: ["ContrastSearchField"],
    category: "Inputs & selection",
    guideline: "Search field",
    demos: [
      d("basic", "Search", `
ContrastSearchField(
  hint: 'Search orders',
  onChanged: (q) => setState(() => query = q),
),
const ContrastSearchField(hint: 'Search', enabled: false),`, { layout: "narrow", description: "A white pill with a hairline on the canvas, the neutral fill on a card or sheet. Type to reveal the clear button; clearing keeps focus." }),
    ],
  },
  {
    slug: "promo-code-field",
    name: "Promo code field",
    react: "PromoCodeField",
    dart: ["ContrastPromoCodeField"],
    category: "Inputs & selection",
    guideline: "Text field",
    demos: [
      d("basic", "Typed, refused, applied", `
ContrastPromoCodeField(
  onApply: checkCode,
  error: refused ? 'This code has expired.' : null,
  applied: code, // 'SAVE20' once it is accepted
  appliedSummary: '20% off your order',
  onRemove: () => setState(() => code = null),
),`, { layout: "narrow", description: "Try SAVE20, or any other code to see it refused." }),
    ],
  },
  {
    slug: "checkbox",
    name: "Checkbox",
    react: "Checkbox",
    dart: ["ContrastCheckbox"],
    category: "Inputs & selection",
    guideline: "Checkbox",
    demos: [
      d("states", "States", `
ContrastCheckbox(
  label: 'Email me order updates',
  value: updates,
  onChanged: (v) => setState(() => updates = v ?? false),
),
ContrastCheckbox(
  label: 'Select all',
  tristate: true,
  value: null, // indeterminate
  onChanged: toggleAll,
),
ContrastCheckbox(
  label: 'I accept the terms',
  description: 'You can read them before you continue.',
  value: accepted,
  error: accepted ? null : 'Accept the terms to continue.',
  onChanged: (v) => setState(() => accepted = v ?? false),
),
const ContrastCheckbox(label: 'Unavailable', value: true, onChanged: null),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "checklist-item",
    name: "Checklist item",
    react: "ChecklistItem",
    dart: ["ContrastChecklistItem"],
    category: "Inputs & selection",
    guideline: "Checkbox",
    demos: [
      d("basic", "To-dos", `
ContrastChecklistItem(
  title: 'Confirm your address',
  subtitle: 'We deliver to 12 Palm St',
  done: confirmed,
  onChanged: (v) => setState(() => confirmed = v),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "add-on-card",
    name: "Add-on card",
    react: "AddOnCard",
    dart: ["ContrastAddOnCard"],
    category: "Inputs & selection",
    guideline: "Options: tiles, cards, product options",
    demos: [
      d("basic", "Paid extras", `
ContrastAddOnCard(
  title: 'Gift wrapping',
  price: '4.00',
  unit: 'per item',
  value: wrap, // off until the person turns it on
  onTap: () => setState(() => wrap = !wrap),
),`, { layout: "narrow", description: "Extras are always off by default." }),
    ],
  },
  {
    slug: "radio-group",
    name: "Radio group",
    react: "RadioGroup",
    dart: ["ContrastRadioGroup", "ContrastOption"],
    category: "Inputs & selection",
    guideline: "Radio group",
    demos: [
      d("basic", "Delivery speed", `
ContrastRadioGroup<String>(
  label: 'Delivery',
  value: speed,
  onChanged: (v) => setState(() => speed = v),
  options: const [
    ContrastOption(value: 'standard', label: 'Standard', description: '3–5 days · Free'),
    ContrastOption(value: 'express', label: 'Express', description: 'Tomorrow · 9.00'),
    ContrastOption(value: 'pickup', label: 'Pickup', description: 'Unavailable here', enabled: false),
  ],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "option-tile",
    name: "Option tile",
    react: "OptionTile",
    dart: ["ContrastOptionTile", "ContrastRadio"],
    category: "Inputs & selection",
    guideline: "Options: tiles, cards, product options",
    demos: [
      d("basic", "One of a few", `
ContrastOptionTile(
  icon: ContrastIcons.time,
  title: 'Express',
  subtitle: 'Tomorrow',
  trailing: const ContrastPrice(amount: '9.00'),
  selected: speed == 'express',
  onTap: () => setState(() => speed = 'express'),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "select-card",
    name: "Select card",
    react: "SelectCard",
    dart: ["ContrastSelectCard"],
    category: "Inputs & selection",
    guideline: "Options: tiles, cards, product options",
    demos: [
      d("basic", "A choice with a picture", `
ContrastSelectCard(
  leading: const ContrastAvatar(name: 'Sam Lee'),
  title: 'Sam Lee',
  subtitle: 'Senior stylist',
  tag: const ContrastTag(label: 'Next free'),
  selected: stylist == 'sam',
  onTap: () => setState(() => stylist = 'sam'),
  onInfo: openProfile,
  infoLabel: 'About Sam Lee',
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "option-chip",
    name: "Option chip",
    react: "OptionChip",
    dart: ["ContrastOptionChip"],
    category: "Inputs & selection",
    guideline: "Options: tiles, cards, product options",
    demos: [
      d("basic", "Sizes, one sold out", `
ContrastOptionChip(
  label: 'M',
  selected: size == 'M',
  onTap: () => setState(() => size = 'M'),
),
ContrastOptionChip(
  label: '500 g',
  detail: '12.00',
  selected: weight == 500,
  onTap: () => setState(() => weight = 500),
),
ContrastOptionChip(label: 'XL', selected: false, available: false, onTap: () {}),`, { description: "Sold-out options stay visible, struck through and announced." }),
    ],
  },
  {
    slug: "switch",
    name: "Switch",
    react: "Switch",
    dart: ["ContrastSwitch"],
    category: "Inputs & selection",
    guideline: "Switch",
    demos: [
      d("states", "States", `
ContrastSwitch(
  label: 'Notifications',
  description: 'Order updates and messages',
  value: notify,
  onChanged: (v) => setState(() => notify = v),
),
ContrastSwitch(label: 'Dark mode', value: dark, onChanged: setDark),
const ContrastSwitch(label: 'Location', value: true, onChanged: null),`, { layout: "narrow", description: "Off is an outlined track with a small grey thumb; on is a solid track with a larger thumb carrying a check — never fill alone." }),
    ],
  },
  {
    slug: "chip",
    name: "Chip",
    react: "Chip",
    dart: ["ContrastChip", "ContrastChipKind"],
    category: "Inputs & selection",
    guideline: "Chip",
    demos: [
      d("filter", "Filter", `
for (final f in ['In stock', 'On sale', 'Free delivery'])
  ContrastChip(
    label: f,
    selected: filters.contains(f),
    onSelected: (on) => setState(() => on ? filters.add(f) : filters.remove(f)),
  ),`),
      d("choice", "Choice", `
for (final s in ['S', 'M', 'L', 'XL'])
  ContrastChip(
    label: s,
    kind: ContrastChipKind.choice,
    selected: size == s,
    onSelected: (_) => setState(() => size = s),
  ),`),
      d("input", "Input and disabled", `
for (final name in people)
  ContrastChip(
    label: name,
    kind: ContrastChipKind.input,
    onDeleted: () => setState(() => people.remove(name)),
  ),
const ContrastChip(label: 'Disabled', onSelected: null),`),
    ],
  },
  {
    slug: "suggestion-chip",
    name: "Suggestion chip",
    react: "SuggestionChip",
    dart: ["ContrastSuggestionChip"],
    category: "Inputs & selection",
    guideline: "Chip",
    demos: [
      d("basic", "Recent and popular", `
ContrastSuggestionChip.recent(label: 'linen', onPressed: () => search('linen')),
ContrastSuggestionChip.popular(label: 'canvas tote', onPressed: () => search('canvas tote')),
ContrastSuggestionChip(label: 'Where is my order?', onPressed: ask),`, { description: "A search or prompt to run with one tap; it is never selected." }),
    ],
  },
  {
    slug: "chip-group",
    name: "Chip group",
    react: "ChipGroup",
    dart: ["ContrastChipGroup"],
    category: "Inputs & selection",
    guideline: "Chip",
    demos: [
      d("basic", "Wrapping rows", `
ContrastChipGroup(
  children: [
    for (final f in filters)
      ContrastChip(
        label: f,
        selected: on.contains(f),
        onSelected: (v) => toggle(f, v),
      ),
  ],
),`, { layout: "narrow", description: "8px apart across and down; choosing a chip never changes its width, so rows never reflow." }),
    ],
  },
  {
    slug: "segmented-control",
    name: "Segmented control",
    react: "SegmentedControl",
    dart: ["ContrastSegmentedControl", "ContrastOption"],
    category: "Inputs & selection",
    guideline: "Segmented control",
    demos: [
      d("basic", "Three segments", `
ContrastSegmentedControl<String>(
  selected: range,
  onChanged: (v) => setState(() => range = v),
  segments: const [
    ContrastOption(value: 'day', label: 'Day'),
    ContrastOption(value: 'week', label: 'Week'),
    ContrastOption(value: 'month', label: 'Month'),
  ],
),`, { layout: "narrow", description: "A white track with a hairline; the selected segment is an outlined pill that slides to the choice. Use arrow keys to move." }),
      d("two", "Two segments, icons, disabled", `
ContrastSegmentedControl<String>(
  selected: when,
  onChanged: (v) => setState(() => when = v),
  segments: const [
    ContrastOption(value: 'upcoming', label: 'Upcoming'),
    ContrastOption(value: 'past', label: 'Past'),
  ],
),
ContrastSegmentedControl<String>(
  selected: view,
  onChanged: (v) => setState(() => view = v),
  segments: const [
    ContrastOption(value: 'list', label: 'List', icon: ContrastIcons.grid),
    ContrastOption(value: 'map', label: 'Map', icon: ContrastIcons.location),
  ],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "quantity-stepper",
    name: "Quantity stepper",
    react: "QuantityStepper",
    dart: ["ContrastQuantityStepper"],
    category: "Inputs & selection",
    guideline: "Quantity stepper",
    demos: [
      d("basic", "Bounds", `
ContrastQuantityStepper(
  value: qty,
  min: 1,
  max: 10,
  semanticLabel: 'Quantity',
  onChanged: (v) => setState(() => qty = v),
),
ContrastQuantityStepper(
  value: extras, // min is 0, so the last minus is a bin
  semanticLabel: 'Extras',
  onChanged: (v) => setState(() => extras = v),
),`, { layout: "narrow", description: "At the bounds the button disables; screen readers adjust the value. Minus stays on the left in every language, like a number line." }),
    ],
  },
  {
    slug: "slider",
    name: "Slider",
    react: "Slider",
    dart: ["ContrastSlider"],
    category: "Inputs & selection",
    guideline: "Slider",
    demos: [
      d("basic", "Continuous and stepped", `
ContrastSlider(
  label: 'Volume',
  value: volume,
  onChanged: (v) => setState(() => volume = v),
),
ContrastSlider(
  label: 'Distance',
  value: km,
  min: 0,
  max: 50,
  divisions: 10,
  format: (v) => '\${v.round()} km',
  onChanged: (v) => setState(() => km = v),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "range-slider",
    name: "Range slider",
    react: "RangeSlider",
    dart: ["ContrastRangeSlider"],
    category: "Inputs & selection",
    guideline: "Slider",
    demos: [
      d("basic", "A price range", `
ContrastRangeSlider(
  label: 'Price',
  values: range, // RangeValues(20, 80)
  min: 0,
  max: 200,
  divisions: 20,
  onChanged: (v) => setState(() => range = v),
),`, { layout: "narrow", description: "The bounds are written in words, so the range reads the same in both directions." }),
    ],
  },
  {
    slug: "rating-input",
    name: "Rating input",
    react: "RatingInput",
    dart: ["ContrastRatingInput"],
    category: "Inputs & selection",
    guideline: "Reviews & ratings",
    demos: [
      d("basic", "Rate", `
ContrastRatingInput(
  value: score,
  onChanged: (v) => setState(() => score = v),
),`, { description: "Five 48px solid stars and a word for the score. Arrow keys adjust." }),
    ],
  },
  {
    slug: "date-field",
    name: "Date field",
    react: "DateField",
    dart: ["ContrastDateField", "ContrastDatePicker"],
    category: "Inputs & selection",
    guideline: "Date field & date picker",
    demos: [
      d("basic", "Pick a date", `
ContrastDateField(
  label: 'Delivery date',
  value: date,
  first: DateTime.now(),
  last: DateTime.now().add(const Duration(days: 60)),
  helper: 'We deliver Monday to Saturday.',
  onChanged: (d) => setState(() => date = d),
),

// Or open the calendar directly:
final picked = await ContrastDatePicker.show(
  context,
  initial: date,
  first: DateTime.now(),
  last: DateTime(2027, 12, 31),
);`, { layout: "narrow" }),
      d("states", "Error and disabled", `
ContrastDateField(
  label: 'Date of birth',
  value: null,
  first: DateTime(1920),
  last: DateTime.now(),
  error: 'Enter your date of birth.',
  onChanged: setBirthday,
),
ContrastDateField(
  label: 'Start date',
  value: null,
  first: DateTime.now(),
  last: DateTime(2027, 12, 31),
  onChanged: null, // disabled
),`, { layout: "narrow" }),
    ],
  },

  /* ── Containers & content ── */
  {
    slug: "card",
    name: "Card",
    react: "Card",
    dart: ["ContrastCard", "ContrastCardVariant"],
    category: "Containers & content",
    guideline: "Card",
    demos: [
      d("variants", "Outlined, filled, selectable", `
ContrastCard(
  child: Text('Outlined: white, hairline, 20dp corners, no shadow.'),
),
ContrastCard(
  variant: ContrastCardVariant.filled,
  child: Text('Filled: quiet grouping on a white sheet.'),
),
ContrastCard(
  selected: plan == 'pro',
  onTap: () => setState(() => plan = 'pro'),
  semanticLabel: 'Pro plan',
  child: const PlanSummary(),
),`, { layout: "stretch" }),
      d("media", "With media", `
ContrastCard(
  onTap: openProduct,
  media: Image.network(product.image, height: 160, fit: BoxFit.cover),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Linen overshirt', style: context.type.titleMedium),
      const ContrastPrice(amount: '49.00', original: '69.00'),
    ],
  ),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "list-tile",
    name: "List tile",
    react: "ListTile",
    dart: ["ContrastListTile"],
    category: "Containers & content",
    guideline: "List tile",
    demos: [
      d("basic", "Rows", `
ContrastListTile(
  leadingIcon: ContrastIcons.person,
  title: 'Account',
  subtitle: 'Name, email, phone',
  showChevron: true,
  onTap: openAccount,
),
ContrastListTile(
  leading: const ContrastAvatar(name: 'Alex Kim'),
  title: 'Alex Kim',
  subtitle: 'Last seen today',
  trailing: const Text('09:41'),
),
ContrastListTile(title: 'English', selected: true, onTap: () {}),
const ContrastListTile(title: 'Offline maps', subtitle: 'Not available', enabled: false),
ContrastListTile(
  leadingIcon: ContrastIcons.logout,
  title: 'Sign out',
  destructive: true,
  onTap: confirmSignOut,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "icon-bubble",
    name: "Icon bubble",
    react: "IconBubble",
    dart: ["ContrastIconBubble"],
    category: "Containers & content",
    guideline: "List tile",
    demos: [
      d("basic", "Sizes", `
const ContrastIconBubble(icon: ContrastIcons.card),
const ContrastIconBubble(icon: ContrastIcons.location, size: ContrastSize.avatarLg, iconSize: ContrastSize.iconMd),`),
    ],
  },
  {
    slug: "accordion",
    name: "Accordion",
    react: "Accordion",
    dart: ["ContrastAccordion"],
    category: "Containers & content",
    guideline: "Accordion",
    demos: [
      d("basic", "Card and flat", `
ContrastAccordion(
  title: 'Delivery and returns',
  summary: 'Free over 50.00',
  initiallyOpen: true,
  child: const Text('Orders arrive in 3–5 days. Send anything back within 30 days.'),
),
ContrastAccordion(
  flat: true, // hairlines, for questions in a list
  title: 'Can I change my order?',
  child: const Text('Yes, until it is packed.'),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "divider",
    name: "Divider",
    react: "Divider",
    dart: ["ContrastDivider"],
    category: "Containers & content",
    guideline: "Divider & section header",
    demos: [
      d("basic", "Hairline and labelled", `
const ContrastDivider(),
const ContrastDivider(indent: ContrastSpace.lg),
const ContrastDivider(label: 'or'),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "section-header",
    name: "Section header",
    react: "SectionHeader",
    dart: ["ContrastSectionHeader"],
    category: "Containers & content",
    guideline: "Divider & section header",
    demos: [
      d("basic", "With and without action", `
const ContrastSectionHeader(title: 'Recent orders', subtitle: 'Last 30 days'),
ContrastSectionHeader(
  title: 'New arrivals',
  actionLabel: 'See all', // the whole header becomes one 48dp row
  onAction: openAll,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "badge",
    name: "Badge",
    react: "Badge",
    dart: ["ContrastBadge"],
    category: "Containers & content",
    guideline: "Badge",
    demos: [
      d("basic", "Count and dot", `
ContrastBadge(
  count: 3,
  semanticLabel: '3 unread messages',
  child: const ContrastIcon(ContrastIcons.mail),
),
ContrastBadge(
  count: 120, // shows 99+
  semanticLabel: '120 notifications',
  child: const ContrastIcon(ContrastIcons.notifications),
),
const ContrastBadge(
  semanticLabel: 'New',
  child: ContrastAvatar(name: 'Sam Lee'),
),`),
    ],
  },
  {
    slug: "tag",
    name: "Tag",
    react: "Tag",
    dart: ["ContrastTag", "ContrastTagVariant"],
    category: "Containers & content",
    guideline: "Tag",
    demos: [
      d("variants", "Variants", `
const ContrastTag(label: 'Neutral'),
const ContrastTag(label: 'Outline', variant: ContrastTagVariant.outline),
const ContrastTag(label: 'Strong', variant: ContrastTagVariant.strong),
const ContrastTag(label: 'Express', icon: ContrastIcons.time),`),
      d("status", "Status", `
const ContrastTag(label: 'Scheduled', status: ContrastStatus.info),
const ContrastTag(label: 'Delivered', status: ContrastStatus.success),
const ContrastTag(label: 'Delayed', status: ContrastStatus.warning),
const ContrastTag(label: 'Failed', status: ContrastStatus.error), // 2dp outline`),
    ],
  },
  {
    slug: "avatar",
    name: "Avatar",
    react: "Avatar",
    dart: ["ContrastAvatar"],
    category: "Containers & content",
    guideline: "Avatar",
    demos: [
      d("sizes", "Sizes", `
const ContrastAvatar(name: 'Alex Kim', size: ContrastSize.avatarXs), // 28
const ContrastAvatar(name: 'Alex Kim', size: ContrastSize.avatarSm), // 32
const ContrastAvatar(name: 'Alex Kim'),                              // 48
const ContrastAvatar(name: 'Alex Kim', size: ContrastSize.avatarLg), // 56
const ContrastAvatar(name: 'نور حسن'),                           // initials in any script`),
    ],
  },
  {
    slug: "avatar-group",
    name: "Avatar group",
    react: "AvatarGroup",
    dart: ["ContrastAvatarGroup"],
    category: "Containers & content",
    guideline: "Avatar",
    demos: [
      d("basic", "Overlap and +n", `
const ContrastAvatarGroup(names: ['Alex Kim', 'Sam Lee', 'Noor Hassan']),
const ContrastAvatarGroup(
  names: ['Alex Kim', 'Sam Lee', 'Noor Hassan', 'Rami Aziz', 'Jo Park', 'Mia Chen'],
  max: 4,
),`),
    ],
  },
  {
    slug: "table",
    name: "Table",
    react: "Table",
    dart: ["ContrastTable", "ContrastColumn", "ContrastDataRow"],
    category: "Containers & content",
    guideline: "Table",
    demos: [
      d("basic", "Sortable, selectable", `
ContrastTable(
  sortColumnIndex: sortIndex,
  sortAscending: ascending,
  onSort: (i, asc) => setState(() { sortIndex = i; ascending = asc; }),
  columns: const [
    ContrastColumn('Order'),
    ContrastColumn('Status'),
    ContrastColumn('Items', numeric: true),
    ContrastColumn('Total', numeric: true),
  ],
  rows: [
    for (final o in orders)
      ContrastDataRow(
        selected: selected.contains(o.id),
        onSelectChanged: (v) => toggle(o.id, v),
        cells: [o.id, o.status, '\${o.items}', o.total],
      ),
  ],
),`, { layout: "stretch" }),
    ],
  },
  {
    slug: "info-row",
    name: "Info row",
    react: "InfoRow",
    dart: ["ContrastInfoRow"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Facts", `
const ContrastInfoRow(label: 'Delivery', value: 'Tue, Jan 6', icon: ContrastIcons.calendar),
ContrastInfoRow(
  label: 'Address',
  value: '12 Palm St',
  icon: ContrastIcons.location,
  onTap: openMap, // opens the thing it names
),`, { layout: "narrow", description: "A small label with the value under it. For label–value lines and totals use a summary row." }),
    ],
  },
  {
    slug: "summary-row",
    name: "Summary row",
    react: "SummaryRow",
    dart: ["ContrastSummaryRow"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Lines and a total", `
const ContrastSummaryRow(label: 'Subtotal', value: '68.00'),
const ContrastSummaryRow(label: 'Delivery', value: '4.00', caption: 'Standard, 3–5 days'),
const ContrastSummaryRow(label: 'Total', value: '72.00', emphasized: true),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "key-value-card",
    name: "Key-value card",
    react: "KeyValueCard",
    dart: ["ContrastKeyValueCard"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Order facts", `
ContrastKeyValueCard(
  title: 'Order',
  onEdit: editOrder,
  rows: const [
    ('Order number', '#1042'),
    ('Placed', 'Jan 5, 2027'),
    ('Delivery', 'Standard'),
  ],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "facts-grid",
    name: "Facts grid",
    react: "FactsGrid",
    dart: ["ContrastFactsGrid", "ContrastFact"],
    category: "Containers & content",
    guideline: "Facts, meters, inclusions",
    demos: [
      d("basic", "Three key facts", `
const ContrastFactsGrid(
  facts: [
    ContrastFact(icon: ContrastIcons.time, value: '45 min', label: 'Duration'),
    ContrastFact(icon: ContrastIcons.person, value: '2–6', label: 'People'),
    ContrastFact(icon: ContrastIcons.language, value: 'English', label: 'Language'),
  ],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "meter-row",
    name: "Meter row",
    react: "MeterRow",
    dart: ["ContrastMeterRow"],
    category: "Containers & content",
    guideline: "Facts, meters, inclusions",
    demos: [
      d("basic", "Shares of a whole", `
const ContrastMeterRow(label: 'Photos', value: 0.62, reading: '31 GB'),
const ContrastMeterRow(label: 'Files', value: 0.2, reading: '10 GB'),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "level-meter",
    name: "Level meter",
    react: "LevelMeter",
    dart: ["ContrastLevelMeter"],
    category: "Containers & content",
    guideline: "Facts, meters, inclusions",
    demos: [
      d("basic", "A named level", `
const ContrastLevelMeter(
  label: 'Difficulty',
  levels: ['Easy', 'Moderate', 'Hard'],
  level: 2,
  note: 'Some steps are steep.',
),`, { layout: "narrow", description: "The level is always written out, never shown by the bars alone." }),
    ],
  },
  {
    slug: "inclusion-list",
    name: "Inclusion list",
    react: "InclusionList",
    dart: ["ContrastInclusionList"],
    category: "Containers & content",
    guideline: "Facts, meters, inclusions",
    demos: [
      d("basic", "What a price covers", `
const ContrastInclusionList(
  included: ['All materials', 'Tea and coffee', 'A certificate'],
  excluded: ['Parking', 'Lunch'],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "price",
    name: "Price",
    react: "Price",
    dart: ["ContrastPrice"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Prices", `
const ContrastPrice(amount: '49.00'),
const ContrastPrice(amount: '49.00', original: '69.00'), // read as "Was 69.00"
const ContrastPrice(amount: '12.00', unit: '/ month'),
const ContrastPrice(amount: '19.00', from: 'From'),
const ContrastPrice(amount: '1,299.00', large: true),`),
    ],
  },
  {
    slug: "cart-line",
    name: "Cart line",
    react: "CartLine",
    dart: ["ContrastCartLine"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Basket lines", `
ContrastCartLine(
  image: NetworkImage(item.image),
  title: 'Linen overshirt',
  variant: 'Medium, black',
  price: '49.00',
  quantity: item.quantity,
  onQuantity: (q) => setState(() => item.quantity = q),
  onRemove: () => setState(() => cart.remove(item)), // after the line has collapsed
),`, { layout: "narrow", description: "The last minus is a bin: the line collapses, then it is removed." }),
    ],
  },
  {
    slug: "timeline",
    name: "Timeline",
    react: "Timeline",
    dart: ["ContrastTimeline", "ContrastTimelineItem"],
    category: "Containers & content",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Order tracking", `
const ContrastTimeline(
  items: [
    ContrastTimelineItem(title: 'Order placed', time: 'Jan 5, 09:12', done: true),
    ContrastTimelineItem(title: 'Packed', time: 'Jan 5, 14:30', done: true),
    ContrastTimelineItem(title: 'Out for delivery', time: 'Jan 6, 08:00', detail: 'With courier · 4 stops away'),
    ContrastTimelineItem(title: 'Delivered', time: 'Expected by 18:00'),
  ],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "carousel",
    name: "Carousel",
    react: "Carousel",
    dart: ["ContrastCarousel"],
    category: "Containers & content",
    guideline: "Carousel & page dots",
    demos: [
      d("basic", "Hero slider", `
ContrastCarousel(
  count: slides.length,
  itemBuilder: (context, i) => HeroSlide(slides[i]),
),`, { layout: "narrow", description: "Swipe or drag, use the arrow keys on the dots, or tap a dot. It loops both ways and never moves on its own." }),
    ],
  },
  {
    slug: "page-dots",
    name: "Page dots",
    react: "PageDots",
    dart: ["ContrastPageDots"],
    category: "Containers & content",
    guideline: "Carousel & page dots",
    demos: [
      d("basic", "Position", `
ContrastPageDots(
  count: 5,
  index: page,
  onTap: (i) => controller.animateToPage(i, duration: ContrastMotion.slow, curve: ContrastMotion.standard),
),`),
    ],
  },

  /* ── Reviews ── */
  {
    slug: "stars",
    name: "Stars",
    react: "Stars",
    dart: ["ContrastStars"],
    category: "Reviews",
    guideline: "Reviews & ratings",
    demos: [
      d("basic", "To the nearest half", `
const ContrastStars(rating: 5),
const ContrastStars(rating: 4.6),           // four and a half
const ContrastStars(rating: 2, size: ContrastSize.iconSm),`),
    ],
  },
  {
    slug: "rating",
    name: "Rating",
    react: "Rating",
    dart: ["ContrastRating"],
    category: "Reviews",
    guideline: "Reviews & ratings",
    demos: [d("basic", "Meta", `const ContrastRating(value: 4.6, count: 1204),\nconst ContrastRating(value: 3.9),`)],
  },
  {
    slug: "rating-summary",
    name: "Rating summary",
    react: "RatingSummary",
    dart: ["ContrastRatingSummary"],
    category: "Reviews",
    guideline: "Reviews & ratings",
    demos: [
      d("basic", "Summary", `
const ContrastRatingSummary(
  average: 4.6,
  count: 1204,
  distribution: [0.72, 0.17, 0.06, 0.03, 0.02],
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "review-card",
    name: "Review card",
    react: "ReviewCard",
    dart: ["ContrastReviewCard"],
    category: "Reviews",
    guideline: "Reviews & ratings",
    demos: [
      d("basic", "Review", `
const ContrastReviewCard(
  name: 'Noor Hassan',
  date: 'Jan 3',
  rating: 5,
  text: 'Arrived on time and exactly as described. The fabric is heavier '
      'than I expected, in a good way — it keeps its shape after washing.',
),`, { layout: "narrow", description: "\"More\" appears only when the text is longer than two lines." }),
    ],
  },

  /* ── Tickets & passes ── */
  {
    slug: "ticket",
    name: "Ticket",
    react: "Ticket",
    dart: ["ContrastTicket"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [
      d("receipt", "Order receipt", `
ContrastTicket(
  top: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: const [
      ContrastTicketHeader(
        status: 'Confirmed',
        title: 'Order #1042',
        subtitle: 'Paid with card ending 4242',
      ),
      ContrastSpace.gapXl,
      ContrastTicketRoute(
        from: 'Warehouse', fromDetail: 'Mon 09:00',
        to: 'Home', toDetail: 'Tue 18:00',
        middle: '1 day',
      ),
      ContrastSpace.gapXl,
      ContrastTicketFacts(facts: [('Items', '3'), ('Placed', 'Jan 5'), ('Total', '120.00')]),
    ],
  ),
  stub: const ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show this at pickup'),
),`, { layout: "narrow", description: "Two parts on one surface with a hairline, torn along a dashed line between two round notches." }),
      d("lines", "Receipt lines", `
ContrastTicket(
  top: const ContrastTicketHeader(title: 'Receipt', subtitle: 'Jan 5, 2027 · 14:32'),
  stub: const ContrastTicketLines(
    lines: [('Linen overshirt', '49.00'), ('Canvas tote', '19.00'), ('Delivery', '4.00')],
    total: '72.00',
  ),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "ticket-header",
    name: "Ticket header",
    react: "TicketHeader",
    dart: ["ContrastTicketHeader"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [d("basic", "Header", `const ContrastTicketHeader(\n  status: 'Confirmed',\n  title: 'Order #1042',\n  subtitle: 'Paid with card ending 4242',\n),`, { layout: "narrow" })],
  },
  {
    slug: "ticket-route",
    name: "Ticket route",
    react: "TicketRoute",
    dart: ["ContrastTicketRoute"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [d("basic", "From and to", `const ContrastTicketRoute(\n  from: 'DXB', fromDetail: '08:40',\n  to: 'AMM', toDetail: '11:05',\n  middle: '3h 25m',\n  icon: ContrastIcons.route,\n),`, { layout: "narrow", description: "The start sits on the reading start, so the route mirrors in RTL." })],
  },
  {
    slug: "ticket-facts",
    name: "Ticket facts",
    react: "TicketFacts",
    dart: ["ContrastTicketFacts"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [d("basic", "Facts", `const ContrastTicketFacts(\n  facts: [('Gate', 'B12'), ('Seat', '14A'), ('Boards', '08:10')],\n),`, { layout: "narrow" })],
  },
  {
    slug: "ticket-lines",
    name: "Ticket lines",
    react: "TicketLines",
    dart: ["ContrastTicketLines"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [d("basic", "Lines and total", `const ContrastTicketLines(\n  lines: [('Subtotal', '68.00'), ('Delivery', '4.00')],\n  total: '72.00',\n),`, { layout: "narrow" })],
  },
  {
    slug: "ticket-code",
    name: "Ticket code",
    react: "TicketCode",
    dart: ["ContrastTicketCode", "ContrastTicketCodeStack", "ContrastTicketMeta"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [
      d("basic", "Code and stack", `
const ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show this at pickup'),
const ContrastTicketCodeStack(code: 'DC-2027', hint: 'Gate B'),
const ContrastTicketMeta(ContrastIcons.calendar, 'Jan 5, 09:00'),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "stub-ticket",
    name: "Stub ticket",
    react: "StubTicket",
    dart: ["ContrastStubTicket"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [
      d("basic", "Side stub", `
ContrastStubTicket(
  main: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: const [
      Text('Gym membership'),
      ContrastTicketMeta(ContrastIcons.calendar, 'Valid to Dec 2027'),
      ContrastTicketMeta(ContrastIcons.person, 'Alex Kim'),
    ],
  ),
  stub: const ContrastTicketCodeStack(code: 'GM-88'),
),`, { layout: "narrow", description: "The stub moves to the left in RTL." }),
    ],
  },
  {
    slug: "pass",
    name: "Pass",
    react: "Pass",
    dart: ["ContrastPass"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [
      d("basic", "Pass", `
ContrastPass(
  status: 'Confirmed',
  title: 'Design conference',
  details: const [
    (ContrastIcons.calendar, 'Jan 5, 09:00'),
    (ContrastIcons.location, 'Hall B, Level 2'),
    (ContrastIcons.person, '2 people'),
  ],
  code: 'DC-2027',
  onTap: openPass,
),`, { layout: "narrow" }),
      d("today", "Day of use", `
ContrastPass.today(
  when: 'Today · in 2 hours',
  time: '09:00',
  title: 'Design conference',
  details: const [(ContrastIcons.location, 'Hall B, Level 2')],
  code: 'DC-2027',
  hint: 'Gate B',
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "voucher",
    name: "Voucher",
    react: "Voucher",
    dart: ["ContrastVoucher"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [
      d("basic", "Voucher", `
ContrastVoucher(
  amount: '20%',
  title: 'Off your next order',
  expiry: 'Ends Jan 31',
  code: 'SAVE20',
  onCopy: () => ContrastToast.show(context, 'Code copied'),
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "code-mark",
    name: "Code mark",
    react: "CodeMark",
    dart: ["ContrastCodeMark"],
    category: "Tickets & passes",
    guideline: "Tickets & passes",
    demos: [d("basic", "Deterministic marks", `const ContrastCodeMark(data: 'CX-1042-7Q'),\nconst ContrastCodeMark(data: 'DC-2027', size: 56),`, { description: "A QR-style placeholder drawn from its data: the same data always draws the same mark. Replace with a real QR code in production." })],
  },

  /* ── Messaging ── */
  {
    slug: "chat-bubble",
    name: "Chat bubble",
    react: "ChatBubble",
    dart: ["ContrastChatBubble", "ContrastMessageStatus"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [
      d("thread", "A thread", `
const ContrastChatBubble(
  text: 'Hi! Is the blue one still available?',
  author: 'Alex Kim',
  time: '09:41',
  mine: false,
),
const ContrastChatBubble(
  text: 'Yes — I can hold it for you until Friday.',
  time: '09:42',
  mine: true,
  status: ContrastMessageStatus.read,
),
const ContrastChatBubble(
  text: 'Perfect, thank you!',
  author: 'Alex Kim',
  time: '09:43',
  mine: false,
  grouped: true,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "chat-note",
    name: "Chat note",
    react: "ChatNote",
    dart: ["ContrastChatNote"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [
      d("basic", "A date and an event", `
const ContrastChatNote(text: 'Today'),
const ContrastChatNote(icon: ContrastIcons.check, text: 'Order #1042 was delivered'),`),
    ],
  },
  {
    slug: "typing-indicator",
    name: "Typing indicator",
    react: "TypingIndicator",
    dart: ["ContrastTypingIndicator"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [d("basic", "Typing", `const ContrastTypingIndicator(label: 'Alex is typing…'),`)],
  },
  {
    slug: "chat-composer",
    name: "Chat composer",
    react: "ChatComposer",
    dart: ["ContrastChatComposer"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [d("basic", "Composer", `ContrastChatComposer(\n  docked: true, // the frosted strip at the foot of a thread\n  onSend: (text) => thread.send(text),\n  onAttach: pickFile,\n  onStop: replying ? stopReply : null, // replaces send while a reply is written\n),`, { layout: "narrow", description: "Send turns solid only when there is text; Enter sends, Shift+Enter adds a line." })],
  },
  {
    slug: "quick-replies",
    name: "Quick replies",
    react: "QuickReplies",
    dart: ["ContrastQuickReplies"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [
      d("basic", "One tap sends", `
ContrastQuickReplies(
  options: const ['Yes, please', 'No, thanks', 'Call me'],
  onSelected: send,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "conversation-tile",
    name: "Conversation tile",
    react: "ConversationTile",
    dart: ["ContrastConversationTile"],
    category: "Messaging",
    guideline: "Messaging",
    demos: [
      d("basic", "An inbox", `
ContrastConversationTile(
  title: 'Alex Kim',
  preview: 'Perfect, thank you!',
  time: '09:43',
  unread: 2,
  onTap: openThread,
),
ContrastConversationTile(
  icon: ContrastIcons.ticket,
  title: 'Order #1042',
  preview: 'Your order is out for delivery.',
  time: 'Mon',
  muted: true,
  onTap: openThread,
),`, { layout: "narrow" }),
    ],
  },

  /* ── Feedback & overlays ── */
  {
    slug: "notice",
    name: "Notice",
    react: "Notice",
    dart: ["ContrastNotice"],
    category: "Feedback & overlays",
    guideline: "Notice (banner)",
    demos: [
      d("status", "Status without colour", `
const ContrastNotice(
  status: ContrastStatus.info,
  message: 'Deliveries may take a day longer this week.',
),
const ContrastNotice(
  status: ContrastStatus.success,
  message: 'Your address was saved.',
),
ContrastNotice(
  status: ContrastStatus.warning, // 2dp outline
  title: 'Card expires soon',
  message: 'Update it before Jan 31 to keep your subscription.',
  actionLabel: 'Update card',
  onAction: openCard,
),
ContrastNotice(
  status: ContrastStatus.error, // 2dp outline, 4dp bar, bold title
  title: 'Payment failed',
  message: 'Your bank declined the charge. Try another card.',
  onDismiss: dismiss,
),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "toast",
    name: "Toast",
    react: "useToast",
    dart: ["ContrastToast"],
    category: "Feedback & overlays",
    guideline: "Toast",
    demos: [
      d("basic", "Show a toast", `
ContrastToast.show(context, 'Address saved', status: ContrastStatus.success);

ContrastToast.show(
  context,
  'Item removed',
  actionLabel: 'Undo', // stays 5s with an action, 3s without
  onAction: restore,
);`, { description: "Press a button to show a toast: a compact dark bar with tight 4px corners, just above the navigation." }),
      d("static", "Anatomy", `// Inverse surface, status icon, one line, one optional action.\nContrastToast.show(context, 'Saved to favourites', actionLabel: 'View');`, { layout: "narrow" }),
    ],
  },
  {
    slug: "dialog",
    name: "Dialog",
    react: "Dialog",
    dart: ["ContrastDialog"],
    category: "Feedback & overlays",
    guideline: "Dialog",
    demos: [
      d("confirm", "Confirm and destructive", `
final ok = await ContrastDialog.confirm(
  context,
  title: 'Send the order?',
  message: 'We charge your card when the order ships.',
  confirmLabel: 'Send order',
);

final delete = await ContrastDialog.destructive(
  context,
  title: 'Delete this address?',
  message: 'You can add it again later.',
  confirmLabel: 'Delete',  // the destructive pill, never the filled primary
);`),
      d("static", "Anatomy", `ContrastDialog(\n  icon: ContrastIcons.lock,\n  title: 'Sign in again',\n  message: 'For your security we need you to confirm it is you.',\n  actions: [ /* tertiary Cancel, primary Continue */ ],\n)`),
    ],
  },
  {
    slug: "bottom-sheet",
    name: "Bottom sheet",
    react: "BottomSheet",
    dart: ["ContrastBottomSheet", "ContrastSheet", "ContrastSheetHandle"],
    category: "Feedback & overlays",
    guideline: "Bottom sheet",
    demos: [
      d("open", "Open a sheet", `
final sort = await ContrastBottomSheet.show<String>(
  context,
  title: 'Sort by',
  child: ContrastRadioGroup<String>( /* … */ ),
  actions: [
    ContrastButton(
      label: 'Apply',
      expand: true,
      onPressed: () => Navigator.pop(context, choice),
    ),
  ],
);`),
      d("static", "Embedded sheet layout", `
ContrastSheet(
  title: 'Filters',
  canvas: true, // fields inside flip to white
  child: filterFields,
  actions: [ContrastButton(label: 'Show 24 results', expand: true, onPressed: apply)],
)`, { layout: "narrow" }),
    ],
  },
  {
    slug: "result-header",
    name: "Result header",
    react: "ResultHeader",
    dart: ["ContrastResultHeader"],
    category: "Feedback & overlays",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Outcomes", `
const ContrastResultHeader(
  title: 'Payment complete',
  message: 'A receipt is on its way to your inbox.',
  reference: ('Order number', '#1042'),
),
const ContrastResultHeader(
  status: ContrastStatus.error,
  title: 'Payment failed',
  message: 'Nothing was charged. Try another card.',
),`),
    ],
  },
  {
    slug: "action-footer",
    name: "Action footer",
    react: "ActionFooter",
    dart: ["ContrastActionFooter"],
    category: "Feedback & overlays",
    guideline: "Checkout & details",
    demos: [
      d("basic", "Checkout footer", `
Scaffold(
  body: cart,
  bottomNavigationBar: ContrastActionFooter(
    totalLabel: 'Total',
    total: '120.00',
    original: '140.00',
    actionLabel: 'Pay now',
    loading: paying,
    onAction: pay,
    secondaryLabel: 'Keep shopping',
    onSecondary: () => Navigator.pop(context),
  ),
)`, { layout: "narrow" }),
    ],
  },
  {
    slug: "progress-bar",
    name: "Progress bar",
    react: "ProgressBar",
    dart: ["ContrastProgressBar"],
    category: "Feedback & overlays",
    guideline: "Progress bar, spinner, skeleton",
    demos: [
      d("basic", "Determinate and indeterminate", `
const ContrastProgressBar(value: 0.64, label: 'Uploading 3 of 5'),
const ContrastProgressBar(label: 'Preparing your files'), // indeterminate`, { layout: "narrow" }),
    ],
  },
  {
    slug: "spinner",
    name: "Spinner",
    react: "Spinner",
    dart: ["ContrastSpinner"],
    category: "Feedback & overlays",
    guideline: "Progress bar, spinner, skeleton",
    demos: [d("basic", "Sizes", `const ContrastSpinner(size: ContrastSize.iconSm),\nconst ContrastSpinner(),\nconst ContrastSpinner(size: ContrastSize.iconLg, semanticLabel: 'Loading orders'),`)],
  },
  {
    slug: "skeleton",
    name: "Skeleton",
    react: "Skeleton",
    dart: ["ContrastSkeleton"],
    category: "Feedback & overlays",
    guideline: "Progress bar, spinner, skeleton",
    demos: [
      d("basic", "A loading row", `
Row(children: [
  const ContrastSkeleton.circle(),
  ContrastSpace.gapMd,
  Expanded(
    child: Column(children: const [
      ContrastSkeleton(width: 160),
      ContrastSpace.gapSm,
      ContrastSkeleton(height: ContrastSpace.md),
    ]),
  ),
]),`, { layout: "narrow" }),
    ],
  },
  {
    slug: "empty-state",
    name: "Empty state",
    react: "EmptyState",
    dart: ["ContrastEmptyState", "ContrastEmptyKind"],
    category: "Feedback & overlays",
    guideline: "Empty state",
    demos: [
      d("kinds", "Empty, no results, error, offline", `
ContrastEmptyState(
  title: 'No orders yet',
  message: 'When you buy something it shows up here.',
  actionLabel: 'Start shopping',
  onAction: openShop,
),
ContrastEmptyState(
  kind: ContrastEmptyKind.noResults,
  title: 'No results for “linen”',
  message: 'Check the spelling or clear the filters.',
  actionLabel: 'Clear filters',
  onAction: clearFilters,
),
ContrastEmptyState(kind: ContrastEmptyKind.error, title: 'Something went wrong', actionLabel: 'Retry', onAction: retry),
ContrastEmptyState(kind: ContrastEmptyKind.offline, title: 'You are offline', actionLabel: 'Retry', onAction: retry),`, { layout: "stretch" }),
    ],
  },
  {
    slug: "tooltip",
    name: "Tooltip",
    react: "Tooltip",
    dart: ["ContrastTooltip"],
    category: "Feedback & overlays",
    guideline: "Tooltip",
    demos: [
      d("basic", "Hover or focus", `
ContrastTooltip(
  message: 'Delivery takes 1–2 days',
  child: const ContrastIcon(ContrastIcons.info, semanticLabel: 'Delivery info'),
),
// Icon buttons show their semanticLabel as a tooltip automatically.`),
    ],
  },

  /* ── Navigation ── */
  {
    slug: "top-bar",
    name: "Top bar",
    react: "TopBar",
    dart: ["ContrastTopBar"],
    category: "Navigation",
    guideline: "Top bar & headers",
    demos: [
      d("title", "Title form", `
ContrastTopBar(
  title: 'Order #1042',
  onBack: () => Navigator.pop(context),
  actions: [
    ContrastIconButton(icon: ContrastIcons.share, semanticLabel: 'Share', onPressed: share),
    ContrastMenu(items: [/* … */], variant: ContrastIconButtonVariant.surface),
  ],
),`, { layout: "stretch" }),
      d("home", "Home form", `
ContrastTopBar.home(
  onSearch: openSearch,
  onMenu: openMenu,
  // mark: YourLogo(),
),`, { layout: "stretch" }),
    ],
  },
  {
    slug: "sliver-header",
    name: "Sliver header",
    react: "FrostedHeader",
    dart: ["ContrastSliverHeader"],
    category: "Navigation",
    guideline: "Top bar & headers",
    demos: [
      d("basic", "Frosts under scroll", `
CustomScrollView(
  slivers: [
    ContrastSliverHeader(
      title: 'Orders',
      onBack: () => Navigator.pop(context),
      revealTitle: true, // the page starts with its own large heading
    ),
    SliverToBoxAdapter(child: Text('Orders', style: context.type.headlineMedium)),
    SliverList.list(children: orderTiles),
  ],
)`, { layout: "stretch", description: "Scroll inside the preview: solid at rest, the canvas over a blur once content runs under it." }),
    ],
  },
  {
    slug: "tab-bar",
    name: "Tab bar",
    react: "TabBar",
    dart: ["ContrastTabBar"],
    category: "Navigation",
    guideline: "Tabs",
    demos: [
      d("basic", "Tabs", `
DefaultTabController(
  length: 4,
  child: Column(children: [
    const ContrastTabBar(labels: ['Overview', 'Reviews', 'Specs', 'Q&A']),
    Expanded(child: TabBarView(children: pages)),
  ]),
)`, { layout: "stretch", description: "An outlined pill slides behind the selected tab. Use arrow keys, Home and End." }),
    ],
  },
  {
    slug: "bottom-nav",
    name: "Bottom navigation",
    react: "BottomNav",
    dart: ["ContrastBottomNav", "ContrastDestination", "ContrastNavStyle"],
    category: "Navigation",
    guideline: "Bottom navigation & navigation rail",
    demos: [
      d("island", "Island (default)", `
Scaffold(
  extendBody: true, // content scrolls under the floating island
  body: pages[index],
  bottomNavigationBar: ContrastBottomNav(
    selectedIndex: index,
    onSelected: (i) => setState(() => index = i),
    destinations: const [
      ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
      ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
      ContrastDestination(icon: ContrastIcons.cart, label: 'Cart', badgeCount: 2),
      ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
    ],
  ),
)`, { layout: "stretch", description: "A frosted ink pill floating above the page. The current tab is a white pill that slides and is the only one that shows its label; screen readers hear every name." }),
      d("docked", "Docked", `
ContrastBottomNav(
  style: ContrastNavStyle.docked,
  selectedIndex: index,
  onSelected: select,
  destinations: destinations,
)`, { layout: "stretch" }),
    ],
  },
  {
    slug: "navigation-rail",
    name: "Navigation rail",
    react: "NavigationRail",
    dart: ["ContrastNavigationRail"],
    category: "Navigation",
    guideline: "Bottom navigation & navigation rail",
    demos: [
      d("basic", "Rail", `
// At 600dp and wider (ContrastSize.railBreakpoint):
Row(children: [
  ContrastNavigationRail(
    selectedIndex: index,
    onSelected: select,
    destinations: destinations,
  ),
  Expanded(child: pages[index]),
])`, { layout: "stretch" }),
    ],
  },
  {
    slug: "menu",
    name: "Menu",
    react: "Menu",
    dart: ["ContrastMenu", "ContrastMenuItem"],
    category: "Navigation",
    guideline: "Menu",
    demos: [
      d("basic", "Overflow menu", `
ContrastMenu(
  items: [
    ContrastMenuItem(label: 'Edit', icon: ContrastIcons.edit, onSelected: edit),
    ContrastMenuItem(label: 'Share', icon: ContrastIcons.share, onSelected: share),
    ContrastMenuItem(label: 'Delete', destructive: true, onSelected: confirmDelete),
  ],
)`, { description: "Items are pills inset 4px from the menu's 8px corners, so the highlight is a pill." }),
    ],
  },
  {
    slug: "pagination",
    name: "Pagination",
    react: "Pagination",
    dart: ["ContrastPagination"],
    category: "Navigation",
    guideline: "Pagination",
    demos: [d("basic", "Pages", `ContrastPagination(\n  page: page,\n  pageCount: 12,\n  onPageChanged: (p) => setState(() => page = p),\n)`)],
  },
  {
    slug: "step-indicator",
    name: "Step indicator",
    react: "StepIndicator",
    dart: ["ContrastStepIndicator"],
    category: "Navigation",
    guideline: "Step indicator",
    demos: [d("basic", "Steps", `ContrastStepIndicator(\n  steps: const ['Cart', 'Delivery', 'Payment', 'Review'],\n  current: step,\n)`, { layout: "narrow" })],
  },

  /* ── Page templates ── */
  {
    slug: "list-page",
    name: "List page",
    react: "ListPage",
    dart: ["ContrastListPage"],
    category: "Page templates",
    guideline: "Action bar & page templates",
    demos: [
      d("basic", "A titled list", `
ContrastListPage(
  title: 'Orders',
  onBack: () => Navigator.pop(context),
  header: const ContrastSearchField(hint: 'Search orders'), // stays under the bar
  children: [for (final o in orders) OrderTile(o)],
)`, { layout: "stretch", description: "A bar, an optional fixed header, a scrolling list and one bar at the foot: lists, forms, settings, checkout steps." }),
    ],
  },
  {
    slug: "detail-page",
    name: "Detail page",
    react: "DetailPage",
    dart: ["ContrastDetailPage"],
    category: "Page templates",
    guideline: "Action bar & page templates",
    demos: [
      d("basic", "Opens with a photo", `
ContrastDetailPage(
  media: Image.network(product.image, fit: BoxFit.cover),
  onBack: () => Navigator.pop(context),
  actions: (context, onImage) => [
    ContrastFavoriteButton(selected: saved, onImage: onImage, onChanged: setSaved),
  ],
  floatingBar: ContrastActionBar(
    price: '49.00',
    actionLabel: 'Add to cart',
    onAction: addToCart,
  ),
  children: productDetails,
)`, { layout: "stretch", description: "Scroll inside the preview: the bar frosts once the photo has passed." }),
    ],
  },
];

export const categories: Category[] = [
  "Actions",
  "Inputs & selection",
  "Containers & content",
  "Reviews",
  "Tickets & passes",
  "Messaging",
  "Feedback & overlays",
  "Navigation",
  "Page templates",
];

export function getComponent(slug: string) {
  return components.find((c) => c.slug === slug);
}
