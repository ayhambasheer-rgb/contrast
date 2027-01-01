import { createCn } from "cn/config";

// Teach the class merger Contrast's token names, so `text-title-large`
// (a size) and `text-text-primary` (a colour role) never cancel out and
// `p-lg` / `p-xl` resolve like built-in steps.
const space = ["none", "xxs", "xs", "sm", "md", "lg", "lg-plus", "xl", "xxl", "section", "xxxl", "huge", "page"];
const typeRoles = [
  "display-large", "display-medium", "display-small",
  "headline-large", "headline-medium", "headline-small",
  "title-large", "title-medium", "title-small",
  "body-large", "body-medium", "body-small",
  "label-large", "label-medium", "label-small",
];
const radii = [
  "none", "xs", "sm", "md", "lg", "xl", "xxl", "xxxl", "full",
  "control", "field", "card", "container", "dialog", "toast", "tooltip", "pressed", "media", "menu",
];

export const cn = createCn({
  extend: {
    theme: {
      spacing: space,
      text: typeRoles,
      radius: radii,
      "font-weight": ["regular", "medium", "semibold", "bold"],
      leading: ["tight", "body"],
      ease: ["standard", "enter", "exit", "spring"],
      shadow: ["floating"],
    },
  },
});
