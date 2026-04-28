---
name: React Architectural Decisions
description: Architectural decisions for the React frontend — stack choices, patterns, and rationale
type: project
---

# React Architectural Decisions

> Fill in the bracketed values with your actual choices. This file is the source of truth Claude uses when suggesting code.

---

## Structure

### Framework & Version
- **Choice:** React [VERSION]
- **Why:** [e.g., "team familiarity, ecosystem size, Next.js compatibility"]

### State Management
- **Choice:** `createStore` factory built on `useSyncExternalStore` (see `code-standards.md`)
- **Why:** No third-party library needed — subscription-based slices mean only the component subscribed to a slice re-renders when that slice changes. Eliminates over-rendering without the boilerplate of Redux or the opacity of Zustand internals.
- **Pattern:**
  - Local/ephemeral state → `useState`
  - Shared state within a module → `createStore` slice in `modules/<domain>/store/`
  - Global state (auth, theme, locale) → `createStore` slice in `lib/stores/`
  - Never use plain `useContext` + `useState` as a store — it re-renders all consumers on every change

### Styling
- **Choice:** Tailwind CSS
- **Why:** Utility-first — styles live next to markup, no context switching between files, dead CSS is purged automatically in prod builds.
- **Conventions:**
  - No inline `style={{}}` props unless the value is genuinely dynamic (e.g., a JS-computed pixel value). Use Tailwind utilities for everything else.
  - No separate `.css` or `.module.css` files for component styles.
  - Conditional classes via `clsx` or `cn` helper — never string concatenation.
  - Shared design tokens (colors, spacing, breakpoints) live in `tailwind.config.ts`, not hardcoded in class strings.

### Folder Structure
- **Choice:** Module-based
- **Why:** Each module is self-contained — all concerns for a domain live together. New engineers find everything for a feature in one place; deleting a feature is a single folder removal with no cross-cutting cleanup.
- **Layout:**
  ```
  src/
    modules/
      <module-name>/         # one folder per domain (e.g. auth, dashboard, billing)
        components/          # UI components scoped to this module
        pages/               # route-level components for this module
        routes/              # route definitions for this module — exported to root router
        hooks/               # custom hooks (data fetching, business logic)
        services/            # API call functions (no React, pure async)
        utils/               # pure helper functions scoped to this module
        constants/           # enums, string literals, config values
        index.ts             # public barrel — only export what other modules need
    shared/
      components/            # truly reusable UI primitives (Button, Modal, Input…)
      hooks/                 # cross-module hooks
      services/              # shared API utilities (http client, interceptors)
      utils/                 # cross-module helpers
      constants/             # app-wide constants (routes, query keys, env)
    lib/                     # third-party wrappers and createStore factory
    app/
      router.tsx             # root router — imports and composes all module routes
      App.tsx                # root App component, global providers
  ```
- **Routing convention:**
  - Each module defines its own routes in `routes/index.tsx` and exports a single route array or route object.
  - The root `app/router.tsx` imports every module's routes and composes them into one router — it never defines page components directly.
  - Lazy-load every page component at the route level using `React.lazy` + `import()`.
  - Example:
    ```ts
    // modules/auth/routes/index.tsx
    const LoginPage  = React.lazy(() => import('../pages/LoginPage'));
    const SignupPage = React.lazy(() => import('../pages/SignupPage'));

    export const authRoutes = [
      { path: '/login',  element: <LoginPage /> },
      { path: '/signup', element: <SignupPage /> },
    ];

    // app/router.tsx
    import { authRoutes }      from '@/modules/auth/routes';
    import { dashboardRoutes } from '@/modules/dashboard/routes';

    export const router = createBrowserRouter([
      { path: '/', element: <RootLayout />, children: [...authRoutes, ...dashboardRoutes] },
    ]);
    ```
- **Rules:**
  - A module must never import directly from another module's internal folders — only from its `index.ts` barrel.
  - If two modules need the same logic, move it to `shared/` — never duplicate.
  - `pages/` inside a module contains only route components; all real UI lives in `components/`.
  - `routes/` contains only route definitions — no business logic, no UI.
  - `services/` contains only plain async functions — no hooks, no React imports.
  - `constants/` contains only static values — no logic, no derived state.

### Component Library
- **Choice:** [shadcn/ui / MUI / Ant Design / Headless UI / None]
- **Why:** [e.g., "unstyled primitives we own and style ourselves — no vendor lock-in"]

---

## Code Patterns

### API Calls
- **Choice:** Plain async functions in `services/` consumed by TanStack Query hooks (`useQuery`, `useMutation`)
- **Why:** Services remain pure async functions (no React) — trivially testable and reusable. TanStack Query owns loading/error/cache state so hooks don't hand-roll `useState` boilerplate for every fetch. Cache invalidation, background refetching, and optimistic updates are handled without custom logic.
- **Conventions:**
  - `modules/<domain>/services/<resource>.service.ts` — raw API calls, returns typed data, throws on error
  - `modules/<domain>/hooks/use<Resource>.ts` — wraps the service with `useQuery` or `useMutation`
  - Shared HTTP client (base URL, auth headers, interceptors) lives in `shared/services/http.ts`
  - Query keys are typed constants defined in `shared/constants/queryKeys.ts`
  - Never fetch directly inside a component body — always go through a hook
  - Never call `fetch`/`axios` directly in a component — always via a service function

### Form Handling
- **Choice:** [React Hook Form / Formik / Controlled components]
- **Why:** [e.g., "uncontrolled by default — avoids re-rendering on every keystroke"]
- **Convention:** [e.g., "schema validation via Zod, integrated with RHF's resolver"]

### Routing
- **Choice:** [React Router v6 / TanStack Router / Next.js App Router]
- **Why:** [e.g., "standard choice for SPAs, data loaders in v6.4+ reduce boilerplate"]
- **Convention:** Route-level components live in `modules/<domain>/pages/`; lazy-load every page component at the router level

### Error Boundaries
- **Strategy:** [e.g., "one root boundary + one per major feature panel"]
- **Why:** [e.g., "root catches crashes gracefully; feature boundaries prevent one broken panel from killing the whole page"]
- **Convention:** Use `react-error-boundary` library; never write raw class-based boundaries by hand

---

## Rules to Never Break

1. **Functional components only.** Never suggest or generate class components.
2. **Never add a new state management library.** All shared state goes through the `createStore` factory. If it can't, ask the user first — don't reach for Zustand, Redux, or Jotai unilaterally.
3. **Never statically import heavy libraries** (charting, PDF, editor). Always use `React.lazy` + dynamic `import()`.
4. **Never prop-drill more than 2 levels.** Extract to a store slice instead.
5. **Never leave `console.log` or commented-out code in committed files.**
6. **Never use `useEffect` to derive state, transform data, or fetch inside a component.** Derive during render; fetch inside a custom hook's async logic; use event handlers for user actions. `useEffect` is only permitted for subscriptions to external systems.
