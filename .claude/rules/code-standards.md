# Rule: code-standards

**React frontend: state isolation, memoization, context stores, lazy loading, minimal useEffect.**

---

## State Isolation

Extract state-dependent elements into child components. Siblings unaffected by state should never re-render.

```tsx
// Bad: HeavyList re-renders on count change
function Page() {
  const [count, setCount] = useState(0);
  return <><HeavyList /><Counter count={count} setCount={setCount} /></>;
}

// Good: state isolated
function Page() {
  return <><HeavyList /><Counter /></>;
}
function Counter() {
  const [count, setCount] = useState(0);
  return <button onClick={() => setCount(c => c + 1)}>Count: {count}</button>;
}
```

**When:** ≥2 elements, ≥1 is state-independent → extract state + dependents. Keep state close to use.

---

## Memoization (Use Sparingly)

Memoize only when measurable re-render cost exists.

| Scenario | Tool | Condition |
|----------|------|-----------|
| Expensive child, stable props | `React.memo` | Child render is costly |
| Expensive computation | `useMemo` | Calc is heavy (array transform, complex math) |
| Callback to memo'd child | `useCallback` | Without it, child re-renders despite memo |

**When NOT:** primitives, components with ever-changing props, cheap values, state placement issues.

**Priority:** 1) Extract component 2) React.memo 3) useMemo/useCallback

---

## Context for Deep Prop Drilling

Props drilled >2 levels deep use subscription-based store with `useSyncExternalStore` (not naive `useContext`).

```tsx
export function createStore(initialState) {
  let state = initialState;
  const listeners = new Set();
  return {
    setState(patch) {
      state = { ...state, ...(typeof patch === 'function' ? patch(state) : patch) };
      listeners.forEach(l => l());
    },
    useSlice(selector) {
      return useSyncExternalStore(
        listener => (listeners.add(listener), () => listeners.delete(listener)),
        () => selector(state)
      );
    }
  };
}

export const cart = createStore({ count: 0, lastAdded: null });
export const useCartCount = () => cart.useSlice(s => s.count);
export const useLastAdded = () => cart.useSlice(s => s.lastAdded);
```

**Rules:** One store per domain. Selectors must be stable/primitive. No setState during render. Module singletons fine unless multi-instance needed.

---

## Lazy Loading

Heavy libraries/components (≥50 KB) must code-split: `React.lazy` + `Suspense`. Common heavy libs: recharts, d3, react-pdf, monaco-editor, tiptap, leaflet (200 KB–2 MB).

```tsx
const SalesDashboard = React.lazy(() => import('./SalesDashboard'));

export default function App() {
  return <Suspense fallback={<Spinner />}><SalesDashboard /></Suspense>;
}
```

If component can't split, use dynamic import in effect:
```tsx
function ReportPage() {
  const [Viewer, setViewer] = useState(null);
  useEffect(() => {
    import('./PDFViewer').then(m => setViewer(() => m.default));
  }, []);
  if (!Viewer) return <Spinner />;
  return <Viewer src={url} />;
}
```

**Rules:** Lazy reference at module scope. Always provide fallback (not null). Don't lazy <100 KB (network cost exceeds savings). Use framework conventions when available.

---

## Restricted `useEffect`

`useEffect` is last resort. Exhaust alternatives first.

**Permitted:**
- Subscribe to external system (WebSocket, DOM, third-party) with cleanup
- One-time mount setup with `[]` deps
- Dynamic imports when `React.lazy` unavailable
- Sync to non-React store (prefer `useSyncExternalStore`)

**FORBIDDEN:**
| Situation | Use instead |
|-----------|-------------|
| Derive state from props | Compute inline during render |
| Transform data for display | `useMemo` (expensive) or variable (cheap) |
| Fetch on prop change | `TanStack Query` (see api-designs) |
| Reset on prop change | `key` prop to remount |
| Update sibling/parent | Lift state or use store |
| User events | Event handler |
| Fetch on mount | Call service in custom hook async logic, not effect in component |

**Checklist before useEffect:**
1. Compute during render? → Do it.
2. User event? → Event handler.
3. Reset with key? → Use key.
4. Custom hook async? → Move it there.
5. External subscription? → useEffect acceptable.

If 1–4 don't apply and 5 is true, useEffect justified.
