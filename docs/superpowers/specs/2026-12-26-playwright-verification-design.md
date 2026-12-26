# Verification using Playwright

**Intent:** web work is verified in a real browser with Playwright, and the testing credentials used are always created and stated.
**Approaches:** (1) a skill with a short script example, chosen: fits any project. (2) A bundled runner script: every app's login differs, so it would not fit.
**Constraints:** only throwaway accounts in local or test environments; credentials never committed; agent-browser stays for exploring, this skill is for verifying.
**Update:** in Claude Code with Claude in Chrome connected, verify there; otherwise Playwright.
**Update:** every test records page, element, location and locator in `e2e/ui-map.md` and saves its script, so later runs are faster.
