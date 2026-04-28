# Rule: code-standards

**Follow these coding standards when generating or editing frontend React code.**

---

## React — Component Isolation for State

**If a component renders two or more elements but only one depends on a piece of state, extract the state-dependent element into its own component.**

### Why

When state changes, React re-renders the entire component. Elements that don't use that state are re-rendered needlessly. Isolating state into a dedicated child component limits re-renders to only the subtree that actually needs them.

### Rule

> A component that owns state must not also render siblings that are unaffected by that state — unless those siblings are trivially cheap and memoization would be overkill.

### Example — Bad

```tsx
function ProductPage() {
  const [count, setCount] = useState(0);

  return (
    <div>
      <HeavyStaticSidebar />        {/* never depends on count */}
      <ExpensiveProductList />      {/* never depends on count */}
      <button onClick={() => setCount(c => c + 1)}>
        Added {count} items
      </button>
    </div>
  );
}
```

Every `setCount` call re-renders `HeavyStaticSidebar` and `ExpensiveProductList`.

### Example — Good

```tsx
function ProductPage() {
  return (
    <div>
      <HeavyStaticSidebar />
      <ExpensiveProductList />
      <AddToCartCounter />        {/* state lives here */}
    </div>
  );
}

function AddToCartCounter() {
  const [count, setCount] = useState(0);

  return (
    <button onClick={() => setCount(c => c + 1)}>
      Added {count} items
    </button>
  );
}
```

State is colocated with the only element that uses it. Siblings are never re-rendered on state change.

### When This Applies

| Condition | Action |
|-----------|--------|
| Component has ≥ 2 rendered elements and at least one is state-independent | Extract state + dependent element into a child component |
| All elements depend on the same state | Keep them together — extraction adds complexity without benefit |
| Independent siblings are trivially cheap (e.g., a static `<span>`) | Extraction is optional; use judgement |
| State must be shared across multiple children | Lift state up instead; do not duplicate it |

### Corollary — State Colocation

Keep state as close as possible to where it is used. Do not lift state higher than necessary just for convenience — it widens the re-render blast radius.

---

## React — Memoization

Use memoization only when a measurable re-render cost exists. Do not memoize by default.

### Tools

| API | Purpose |
|-----|---------|
| `React.memo` | Prevent a child component from re-rendering when its props haven't changed |
| `useMemo` | Cache an expensive computed value between renders |
| `useCallback` | Stabilize a function reference passed as a prop to a memoized child |

### When to Use

| Situation | Tool | Condition |
|-----------|------|-----------|
| Child receives the same props on every parent re-render but is expensive to render | `React.memo` | Child render is measurably costly |
| Value is derived from props/state via an expensive calculation | `useMemo` | Computation is genuinely heavy (e.g., large array transform, complex math) |
| Callback is passed as prop to a `React.memo` child | `useCallback` | Without it the child re-renders despite `React.memo` |
| Inline object/array passed as prop to a memoized child | `useMemo` | New reference on every render defeats `React.memo` |

### When NOT to Use

- Primitive props (`string`, `number`, `boolean`) — reference equality already holds; `memo` adds overhead for no gain.
- Components that almost always receive new props — memoization cost (cache lookup + comparison) exceeds re-render cost.
- Values that are cheap to recompute — wrapping in `useMemo` is more expensive than just recalculating.
- As a substitute for fixing state placement — always prefer component extraction (see above) before reaching for `memo`.

### Example — `React.memo`

```tsx
// Good: HeavyList is expensive and receives stable props
const HeavyList = React.memo(function HeavyList({ items }: { items: Item[] }) {
  return <ul>{items.map(i => <li key={i.id}>{i.name}</li>)}</ul>;
});

function ProductPage() {
  const [count, setCount] = useState(0);
  const items = useItems();          // stable reference

  return (
    <div>
      <HeavyList items={items} />    {/* skips re-render when count changes */}
      <AddToCartCounter />
    </div>
  );
}
```

### Example — `useMemo` + `useCallback`

```tsx
function FilteredList({ data, filterFn }: Props) {
  // useMemo: avoid re-filtering a large array on every render
  const filtered = useMemo(() => data.filter(filterFn), [data, filterFn]);

  // useCallback: stabilize handler passed to a memo'd child
  const handleSelect = useCallback((id: string) => {
    console.log('selected', id);
  }, []);

  return <MemoizedRow items={filtered} onSelect={handleSelect} />;
}
```

### Priority Order

Prefer these in order — reach for the next only when the previous is insufficient:

1. **Extract the component** so state change never touches unrelated siblings.
2. **`React.memo`** if the child is expensive and receives stable props.
3. **`useMemo` / `useCallback`** to stabilize values/functions that would otherwise break `React.memo`.

---

## React — Context API for Deep Prop Drilling

**When a prop is passed through more than 2 component levels, replace prop drilling with a subscription-based Context store built on `useSyncExternalStore`.**

### Rule

> Props drilled more than 2 levels deep must be moved into a context store. The store must be subscription-based so that each state slice re-renders only the components that subscribe to that specific slice.

Do **not** use plain `useContext` + `useState/useReducer` as the store mechanism — naive context re-renders every consumer on any state change. Use `useSyncExternalStore` to give each slice independent subscription granularity.

### Store Factory

Create a reusable `createStore` factory. Each feature that needs shared state calls it once to get its own isolated store.

```tsx
// lib/createStore.ts
import { useSyncExternalStore } from 'react';

export function createStore<T>(initialState: T) {
  let state = initialState;
  const listeners = new Set<() => void>();

  function getSnapshot() {
    return state;
  }

  function setState(patch: Partial<T> | ((prev: T) => Partial<T>)) {
    const partial = typeof patch === 'function' ? patch(state) : patch;
    state = { ...state, ...partial };
    listeners.forEach(l => l());
  }

  function subscribe(listener: () => void) {
    listeners.add(listener);
    return () => listeners.delete(listener);
  }

  function useSlice<S>(selector: (s: T) => S): S {
    return useSyncExternalStore(subscribe, () => selector(getSnapshot()));
  }

  return { setState, useSlice };
}
```

### Usage — Multiple Independent Slices

```tsx
// stores/cartStore.ts
import { createStore } from '../lib/createStore';

export const cartStore = createStore({
  count: 0,
  lastAdded: null as string | null,
});

// Slice hooks — each subscribes only to its own slice
export const useCartCount   = () => cartStore.useSlice(s => s.count);
export const useLastAdded   = () => cartStore.useSlice(s => s.lastAdded);
export const addItem        = (name: string) =>
  cartStore.setState(s => ({ count: s.count + 1, lastAdded: name }));
```

```tsx
// CountBadge.tsx — re-renders only when `count` changes
function CountBadge() {
  const count = useCartCount();
  return <span>{count}</span>;
}

// LastAddedBanner.tsx — re-renders only when `lastAdded` changes
function LastAddedBanner() {
  const lastAdded = useLastAdded();
  return lastAdded ? <p>Just added: {lastAdded}</p> : null;
}

// ProductPage.tsx — no props drilled, no re-renders here
function ProductPage() {
  return (
    <div>
      <CountBadge />
      <LastAddedBanner />
      <button onClick={() => addItem('Shirt')}>Add to cart</button>
    </div>
  );
}
```

`CountBadge` and `LastAddedBanner` subscribe to different slices. A change to `lastAdded` does **not** re-render `CountBadge`, and vice versa.

### When to Apply

| Condition | Action |
|-----------|--------|
| Prop drilled through 1–2 levels | Keep prop drilling — context adds unnecessary indirection |
| Prop drilled through 3+ levels | Replace with a `createStore` slice |
| Multiple components across the tree read the same value | Replace with a `createStore` slice |
| State is truly global (auth, theme, locale) | Use a dedicated store file; do not co-locate with a single feature |
| State is local to one subtree | Scope the store to that subtree; do not make it global |

### Rules

- One `createStore` call per logical domain (e.g., `cartStore`, `authStore`, `uiStore`). Do not put all state into one store.
- Selectors must be referentially stable or return primitives. Returning a new object on every call defeats `useSyncExternalStore`.
- Never call `setState` during render — only in event handlers or effects.
- Do not wrap the store in a React context unless you need multiple instances (e.g., per-row stores in a list). Module-level singletons are sufficient for global/feature state.

---

## React — Lazy Loading for Heavy Components and Libraries

**Any component or third-party library with a significant bundle footprint must be code-split using `React.lazy` + dynamic `import()` and wrapped in `Suspense`.**

### Rule

> Do not statically import heavy libraries (chart renderers, graph visualizers, rich-text editors, PDF viewers, map SDKs, syntax highlighters, etc.) or large feature components at the top of a file. Lazy-load them so they are excluded from the initial bundle and only fetched when the user actually needs them.

### What Counts as "Heavy"

Flag any import where the library alone adds **>= 50 KB** to the parsed bundle. Common offenders:

| Library | Approx. size (minified) |
|---------|------------------------|
| `recharts`, `chart.js`, `victory` | 200–500 KB |
| `d3` (full) | 500 KB+ |
| `react-pdf`, `pdfjs-dist` | 800 KB+ |
| `monaco-editor` | 2 MB+ |
| `react-quill`, `tiptap` | 300–600 KB |
| `leaflet`, `mapbox-gl` | 300 KB+ |
| Large feature pages (dashboard, report builder) | varies |

### Example — Bad

```tsx
// Bad: ChartsLib is pulled into the initial bundle even if user never visits this page
import { LineChart, BarChart } from 'recharts';

function SalesDashboard() {
  return <LineChart data={data} />;
}
```

### Example — Good

```tsx
// Good: recharts is fetched only when SalesDashboard mounts
const SalesDashboard = React.lazy(() => import('./SalesDashboard'));

function App() {
  return (
    <Suspense fallback={<Spinner />}>
      <SalesDashboard />
    </Suspense>
  );
}
```

```tsx
// SalesDashboard.tsx — static import is fine here; this file is already a lazy chunk
import { LineChart } from 'recharts';

export default function SalesDashboard() {
  return <LineChart data={data} />;
}
```

### Lazy-Loading a Library Directly Inside a Component

When the heavy import is used in only one place and the component itself cannot be split, use a dynamic import inside a `useEffect` or event handler:

```tsx
function ReportPage() {
  const [PDFViewer, setPDFViewer] = useState<React.ComponentType<any> | null>(null);

  useEffect(() => {
    import('./PDFViewer').then(m => setPDFViewer(() => m.default));
  }, []);

  if (!PDFViewer) return <Spinner />;
  return <PDFViewer src={reportUrl} />;
}
```

### Suspense Boundary Placement

| Scenario | Where to place `<Suspense>` |
|----------|-----------------------------|
| Route-level split (pages) | Router level — one boundary per route |
| Feature panel inside a page | Wrap the panel only, not the whole page |
| Modal or drawer content | Wrap the modal body; keep the trigger outside |
| Multiple lazy components on one page | One shared boundary is fine if loading states are acceptable together; use individual boundaries if each needs its own fallback |

### Rules

- Always provide a meaningful `fallback` — never pass `fallback={null}` for anything visible to the user.
- Never place a `React.lazy` call inside a component function — it must be at module scope to avoid recreating the lazy reference on every render.
- For route-based splitting, prefer framework conventions (`Next.js` `dynamic()`, React Router `lazy()`) over bare `React.lazy` when available.
- Do not lazy-load tiny components (`<100 KB`) — the extra network round-trip costs more than it saves.

---

## React — Restricted Use of `useEffect`

**`useEffect` is a last resort, not a general-purpose tool. Exhaust all alternatives before reaching for it.**

### Rule

> Do not use `useEffect` if the same result can be achieved with derived state, event handlers, or a library that handles the side effect for you.

### When `useEffect` IS Permitted

| Use case | Notes |
|----------|-------|
| Subscribing to an external system (WebSocket, DOM event, third-party library) | Must return a cleanup function |
| Triggering a one-time setup on mount (e.g., analytics page view, focus) | Use `[]` dependency array; justify the need |
| Lazy-loading a module or dynamic import that can't use `React.lazy` | See lazy-loading section above |
| Syncing React state to a non-React external store | Prefer `useSyncExternalStore` if possible |

### When `useEffect` is FORBIDDEN

| Situation | Use this instead |
|-----------|-----------------|
| Deriving state from props or other state | Compute inline during render — no `useEffect` + `setState` |
| Transforming data before display | `useMemo` if expensive, plain variable if cheap |
| Resetting state when a prop changes | Use a `key` prop to remount the component |
| Fetching data on mount | Call the service inside the custom hook using an async function; do not wrap in `useEffect` in the component |
| Updating a sibling or parent based on state change | Lift state up or use the store |
| Responding to user events | Use event handlers (`onClick`, `onSubmit`, etc.) |

### Example — Bad

```tsx
// Bad: deriving state with useEffect causes an extra render cycle
function UserGreeting({ userId }: { userId: string }) {
  const [label, setLabel] = useState('');

  useEffect(() => {
    setLabel(userId === 'admin' ? 'Admin' : 'User');
  }, [userId]);

  return <p>{label}</p>;
}
```

```tsx
// Bad: fetching inside a component with useEffect
function UserProfile({ id }: { id: string }) {
  const [user, setUser] = useState(null);

  useEffect(() => {
    fetchUser(id).then(setUser);
  }, [id]);

  return <div>{user?.name}</div>;
}
```

### Example — Good

```tsx
// Good: derive during render — no effect, no extra state
function UserGreeting({ userId }: { userId: string }) {
  const label = userId === 'admin' ? 'Admin' : 'User';
  return <p>{label}</p>;
}
```

```tsx
// Good: fetching lives in the hook, not the component
// modules/users/hooks/useUser.ts
function useUser(id: string) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  // async IIFE — not useEffect
  useState(() => {
    let cancelled = false;
    setLoading(true);
    userService.getUser(id)
      .then(data => { if (!cancelled) setUser(data); })
      .catch(err => { if (!cancelled) setError(err); })
      .finally(() => { if (!cancelled) setLoading(false); });
    return () => { cancelled = true; };
  });

  return { user, loading, error };
}

// UserProfile.tsx — no useEffect in sight
function UserProfile({ id }: { id: string }) {
  const { user, loading, error } = useUser(id);
  if (loading) return <Spinner />;
  if (error) return <ErrorMessage error={error} />;
  return <div>{user?.name}</div>;
}
```

### Checklist Before Writing `useEffect`

Before adding a `useEffect`, answer these questions:

1. Can I compute this value during render instead? → **Do that.**
2. Is this in response to a user event? → **Use an event handler.**
3. Can I reset this with a `key` prop? → **Do that.**
4. Does this belong in a custom hook's async logic? → **Move it there.**
5. Am I subscribing to an external system? → **`useEffect` is acceptable — add cleanup.**

If none of 1–4 apply and 5 is true, `useEffect` is justified.
