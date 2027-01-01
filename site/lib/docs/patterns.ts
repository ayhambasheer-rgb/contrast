// Full-screen templates rendered in phone frames (components/patterns).
export interface PatternDoc {
  slug: string;
  name: string;
  description: string;
  /** Components the screen is composed from. */
  uses: string[];
}

export const patterns: PatternDoc[] = [
  { slug: "home", name: "Home feed", description: "The home form of the top bar, a hero carousel, sections with “See all”, product cards and the floating island.", uses: ["top-bar", "carousel", "section-header", "card", "price", "rating", "bottom-nav"] },
  { slug: "list", name: "List with search & filters", description: "A searchable list: the search pill, filter chips, a result count in words, list rows and pagination.", uses: ["search-field", "chip", "list-tile", "tag", "pagination", "bottom-nav"] },
  { slug: "detail", name: "Detail", description: "A product page that opens with its photo: rating, sizes, a segmented control for sections, key facts and a floating action bar.", uses: ["detail-page", "favorite-button", "option-chip", "segmented-control", "facts-grid", "rating-summary", "review-card", "action-bar"] },
  { slug: "form", name: "Form with validation", description: "A step in a flow: step indicator, labelled fields with helper and error text, a consent checkbox and one primary action.", uses: ["step-indicator", "text-field", "date-field", "radio-group", "checkbox", "notice", "button"] },
  { slug: "settings", name: "Settings", description: "Grouped rows with switches, values and chevrons; the destructive row at the end.", uses: ["top-bar", "section-header", "list-tile", "switch", "segmented-control"] },
  { slug: "checkout", name: "Checkout", description: "Basket lines, a promo code, a delivery choice, a summary and the docked footer with the total.", uses: ["top-bar", "cart-line", "promo-code-field", "option-tile", "summary-row", "action-footer"] },
  { slug: "sign-in", name: "Sign in", description: "The mark, two fields, a primary action, an “or” divider and a secondary path.", uses: ["text-field", "button", "divider"] },
  { slug: "onboarding", name: "Onboarding", description: "A carousel of three statements with page dots, Skip and Continue.", uses: ["carousel", "page-dots", "button"] },
  { slug: "search", name: "Search results", description: "The search pill in the bar, recent searches as removable chips and results as cards with tags.", uses: ["search-field", "chip", "card", "tag", "price"] },
  { slug: "profile", name: "Profile", description: "A large avatar, facts, a pass and a tab bar for the person’s content.", uses: ["avatar", "tab-bar", "pass", "key-value-card", "bottom-nav"] },
  { slug: "chat", name: "Chat", description: "A thread with bubbles, a typing indicator, quick replies and the docked composer.", uses: ["top-bar", "chat-note", "chat-bubble", "typing-indicator", "quick-replies", "chat-composer"] },
  { slug: "states", name: "Empty, error & offline", description: "The same screen loading, empty, failing and offline — every state a list needs.", uses: ["skeleton", "empty-state", "notice", "segmented-control"] },
];

export const getPattern = (slug: string) => patterns.find((p) => p.slug === slug);
