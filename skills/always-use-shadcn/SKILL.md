---
name: always-use-shadcn
description: Use when creating or changing any UI component, page, form, dialog, table, menu or dashboard in a React web project (Next.js, Vite, React Router, Astro with React), or when starting a new web UI with no framework chosen yet
---

# Always Use shadcn

## Overview

UI components in a React web project come from [shadcn/ui](https://ui.shadcn.com). Add the component with the CLI, then compose and style it. Write one by hand only when the registry has nothing that fits.

## Steps

1. **Check the setup.** No `components.json` means run `npx shadcn@latest init` first. A new web UI with no framework chosen is built in React so shadcn applies.
2. **Look before writing.** Check the project's `components/ui/`, then the registry: `npx shadcn@latest search @shadcn -q <name>`.
3. **Add it:** `npx shadcn@latest add <name>`. Read the usage with `npx shadcn@latest docs <name>`.
4. **Compose.** Build app components from the `ui/` pieces. Change looks through variants, `className` and the theme's CSS variables.

## Quick reference

| You need | Add |
|---|---|
| Buttons, inputs, labels | `button input label` |
| Forms | `field` with `input`, `select`, `checkbox`, `radio-group`, `textarea`, `switch` |
| Overlays | `dialog`, `alert-dialog`, `sheet`, `popover`, `tooltip` |
| Menus and navigation | `dropdown-menu`, `tabs`, `breadcrumb`, `sidebar`, `command` |
| Data display | `table`, `card`, `badge`, `chart`, `skeleton` |
| Messages | `alert`, `sonner` |

## Example

```tsx
// Not a hand-made <div className="fixed inset-0 ..."> modal
import { Dialog, DialogContent, DialogTitle, DialogTrigger } from "@/components/ui/dialog"
import { Button } from "@/components/ui/button"

<Dialog>
  <DialogTrigger asChild><Button variant="outline">Edit</Button></DialogTrigger>
  <DialogContent><DialogTitle>Edit profile</DialogTitle></DialogContent>
</Dialog>
```

`asChild` is for Radix-based setups; Base UI ones use `render={<Button />}`. Follow the file in `components/ui/`.

## When it does not fit

- **Not React** (SwiftUI, Vue, Svelte, plain HTML the user asked for): say shadcn/ui does not apply and use the project's own tools.
- **Project already uses another component library** (MUI, Chakra, Ant): say so and ask your human partner before mixing or migrating.
- **Nothing in the registry fits:** compose from existing `ui/` pieces and say which part is custom.

## Common mistakes

- Retyping a component from memory instead of running `add`.
- Using `add --overwrite` on a component the project has customized. Check `add <name> --diff` first.
- Hard-coded colors instead of theme variables (`bg-primary`, `text-muted-foreground`).
