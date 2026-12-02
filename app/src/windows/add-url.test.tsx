import { renderToStaticMarkup } from "react-dom/server";
import { expect, it } from "vitest";
import AddUrlWindow from "./AddUrlWindow";

it("renders a labelled HeroUI address field and disables continuation for an empty address", () => {
  const html = renderToStaticMarkup(<AddUrlWindow />);
  expect(html).toMatch(/<input[^>]*class="[^"]*input-group__input[^"]*"[^>]*>/);
  expect(html).toContain('aria-label="Download address"');
  expect(html).toMatch(/<button[^>]*class="[^"]*button--primary[^"]*"[^>]*disabled[^>]*>Continue<\/button>/);
});
