---
name: verification-using-playwright
description: Use when verifying that a web app change works before calling it done - UI behavior, login and signup flows, forms, protected pages, end-to-end checks in a real browser
---

# Verification Using Playwright

A web change is verified when you drove it in a real browser and read the result: with Claude in Chrome in Claude Code, otherwise with Playwright. Every verification creates testing credentials and states them.

## Record what you find

The next run should not have to search the app again.

**Before testing,** read `e2e/ui-map.md` (or the file of that name in the project's test folder) and reuse its locators and steps.

**After every test,** pass or fail, with either tool:

1. Add or update the map, one section per page:

```markdown
## Login page (`/login`)
| Element | Where on the page | Locator | Leads to |
|---|---|---|---|
| Email field | centre form, first input | `getByLabel('Email')` | - |
| Sign in button | under the password field | `getByRole('button', { name: 'Sign in' })` | `/dashboard` |
```

2. Save the Playwright script as `e2e/verify-<feature>.mjs` so it can be run again. For a Chrome run, write the steps under the map's page section.
3. Commit both with the change. Never put credentials in them.

Record only what you saw working. If a saved locator no longer matches, fix the entry. Keep the plan's verification task unticked until the script and map are saved.

## Which browser tool

- **Claude Code with Claude in Chrome connected** (`mcp__claude-in-chrome__*` tools are available): use Claude in Chrome. It drives your human partner's real Chrome.
- **Anything else**, including Claude Code without it: use Playwright. If you are in Claude Code, mention that `claude --chrome` or `/chrome` connects it.

In Chrome, open a new tab and sign in only with the test account. If the site is already signed in as someone else, or the tool will not type the password, ask your human partner to sign in with the test account, or use Playwright. Check the console and take a screenshot, as below.

## Testing credentials

1. **Create** a dedicated test account with the project's seed script, signup page or test API. Use a `@example.test` email and a random password. If you cannot create one, ask your human partner for a test account.
2. **Pass** them as `TEST_USER_EMAIL` and `TEST_USER_PASSWORD`. Never write them into code or committed files; a git-ignored `.env.test` is fine.
3. **Mention** them in your report, every time.

Only local or test environments. Never create accounts on production, and never use or print a real person's or a live service's credentials.

No login in the app? Still report it: "Testing credentials: none, the app has no sign-in."

## Verify with Playwright

Use the project's Playwright setup if it has one. Otherwise `npm i -D playwright && npx playwright install chromium`, then a script like this:

```js
// verify.mjs
import { chromium } from 'playwright';
const { BASE_URL, TEST_USER_EMAIL, TEST_USER_PASSWORD } = process.env;
const browser = await chromium.launch();
const page = await browser.newPage();
const errors = [];
page.on('pageerror', e => errors.push(e.message));
page.on('console', m => m.type() === 'error' && errors.push(m.text()));
try {
  await page.goto(`${BASE_URL}/login`);
  await page.getByLabel('Email').fill(TEST_USER_EMAIL);
  await page.getByLabel('Password').fill(TEST_USER_PASSWORD);
  await page.getByRole('button', { name: 'Sign in' }).click();
  await page.getByRole('heading', { name: 'Dashboard' }).waitFor({ timeout: 10000 });
  await page.screenshot({ path: 'verify.png', fullPage: true });
  if (errors.length) throw new Error(errors.join('\n'));
  console.log('PASS');
} finally {
  await browser.close();
}
```

With either tool, check the behavior you changed, plus one failure case (wrong password, empty field). Wait for visible results, not fixed delays. Look at the screenshot.

## Report

```
Verification: PASS or FAIL
Tool: Claude in Chrome or Playwright
Checked: <steps and what was seen>
Testing credentials: <email> / <password>  (<environment>, how created)
Screenshot: <path>
Recorded: <map and script files updated>
Not checked: <anything skipped>
```

A run that did not happen is not a PASS. Say what blocked it.
