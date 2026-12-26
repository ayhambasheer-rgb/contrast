// Artifact build: next/link renders a hash link (#components-button).
import * as React from "react";
import { pathToHash } from "../routes";

type Props = Omit<React.AnchorHTMLAttributes<HTMLAnchorElement>, "href"> & { href: string; prefetch?: boolean; replace?: boolean; scroll?: boolean };

const Link = React.forwardRef<HTMLAnchorElement, Props>(function Link({ href, prefetch, replace, scroll, ...rest }, ref) {
  void prefetch;
  void replace;
  void scroll;
  const external = /^[a-z]+:/i.test(href);
  return <a ref={ref} href={external ? href : pathToHash(href)} data-route={external ? undefined : ""} {...rest} />;
});

export default Link;
