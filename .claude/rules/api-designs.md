# Rule: api-designs

**Follow these conventions when writing or reviewing API service functions.**

---

## Service Function Signatures

Every function in `services/` must:
- Accept typed parameters — no `any`, no raw `object`
- Return a typed promise — `Promise<User>`, not `Promise<any>`
- Throw on non-2xx responses — never return `null` to signal failure
- Be a plain `async` function — no React, no hooks, no side effects

```ts
// Good
export async function getUser(id: string): Promise<User> {
  return http.get(`/users/${id}`);
}

// Bad — untyped, swallows errors
export async function getUser(id: string) {
  try {
    return await fetch(`/users/${id}`).then(r => r.json());
  } catch {
    return null;
  }
}
```

---

## Naming

| Operation | Function name |
|-----------|--------------|
| Fetch one | `getUser(id)` |
| Fetch list | `listUsers(filters?)` |
| Create | `createUser(data)` |
| Update (full) | `updateUser(id, data)` |
| Update (partial) | `patchUser(id, patch)` |
| Delete | `deleteUser(id)` |

- Use the resource name, not the HTTP verb (`getUser`, not `fetchUserById`).
- Prefix with the resource noun — not `loadData`, `getData`, or `doRequest`.

---

## HTTP Methods

| Intent | Method |
|--------|--------|
| Read (no side effect) | `GET` |
| Create a new resource | `POST` |
| Replace a resource entirely | `PUT` |
| Update specific fields | `PATCH` |
| Delete a resource | `DELETE` |

Do not use `POST` for reads. Do not use `GET` with a request body.

---

## URL Structure

- Use plural nouns for collections: `/users`, `/orders`, not `/user`, `/order`
- Nest only one level deep: `/users/:id/orders` is fine; `/users/:id/orders/:id/items` is not — flatten or use query params
- No verbs in the path: `/users/:id/deactivate` → `PATCH /users/:id` with `{ active: false }`
- IDs go in the path, filters go in query params: `/users?role=admin&page=2`

---

## Error Handling

Services throw; hooks catch. Never swallow errors silently.

```ts
// services/user.service.ts — throws, never returns null
export async function deleteUser(id: string): Promise<void> {
  await http.delete(`/users/${id}`);
}

// hooks/useDeleteUser.ts — catches, owns error state
function useDeleteUser() {
  const [error, setError] = useState<Error | null>(null);

  async function remove(id: string) {
    try {
      await deleteUser(id);
    } catch (err) {
      setError(err as Error);
    }
  }

  return { remove, error };
}
```

- Never use `console.error` as error handling in a service.
- Never catch and re-throw the same error without adding context.

---

## Response Shape

- Unwrap the envelope in the HTTP client, not in every service: the service receives the data, not `{ data, status, message }`.
- Services return the resource directly: `Promise<User>`, not `Promise<{ user: User }>`.
- List endpoints return an array or a typed pagination object — never a bare `object`.

```ts
// Good
export async function listUsers(): Promise<User[]> {
  return http.get('/users');
}

// Also fine for paginated responses
export async function listUsers(page: number): Promise<Page<User>> {
  return http.get('/users', { params: { page } });
}
```

---

## TanStack Query

**Use TanStack Query (`@tanstack/react-query`) for all data fetching and mutations. Do not use SWR.**

Services remain plain async functions. TanStack Query hooks wrap them — hooks never hand-roll `useState` for loading/error/data.

### Reads — `useQuery`

```ts
// hooks/useUser.ts
import { useQuery } from '@tanstack/react-query';
import { getUser } from '../services/user.service';
import { userKeys } from '@/shared/constants/queryKeys';

export function useUser(id: string) {
  return useQuery({
    queryKey: userKeys.detail(id),
    queryFn: () => getUser(id),
  });
}
```

### Mutations — `useMutation`

```ts
// hooks/useDeleteUser.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { deleteUser } from '../services/user.service';
import { userKeys } from '@/shared/constants/queryKeys';

export function useDeleteUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: deleteUser,
    onSuccess: () => queryClient.invalidateQueries({ queryKey: userKeys.lists() }),
  });
}
```

### Query Keys

All query keys are typed constants in `shared/constants/queryKeys.ts` — never inline strings.

```ts
// shared/constants/queryKeys.ts
export const userKeys = {
  all:        () => ['users']               as const,
  lists:      () => ['users', 'list']       as const,
  detail:     (id: string) => ['users', id] as const,
};
```

### Rules

| Rule | Reason |
|------|--------|
| Service functions throw on error; never return `null` | TanStack Query treats thrown errors as query failures — returning `null` masks them |
| Query keys in `shared/constants/queryKeys.ts` only | Inline strings cause stale-cache bugs when keys drift |
| Invalidate by key family, not by exact key | `userKeys.lists()` invalidates all list variants; exact keys leave stale data |
| No `useEffect` to trigger a refetch | Use `refetch()` from `useQuery` or `invalidateQueries` from the query client |
| `staleTime` set at the `QueryClient` level, not per hook | Per-hook overrides are allowed only when the default is genuinely wrong for that resource |

---

## What Never Goes in a Service

| Thing | Where it belongs |
|-------|-----------------|
| `useState`, `useEffect`, hooks | `hooks/` |
| Toast / notification calls | Event handler in component |
| Navigation / redirect | Event handler or router hook |
| Business logic beyond shaping the request | `utils/` or the hook |
| Auth token injection | `shared/services/http.ts` interceptor |
