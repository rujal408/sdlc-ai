# Rule: api-designs

**Service functions: typed, throw on error, never return null. Use TanStack Query for data fetching.**

---

## Service Functions

Every `services/` function must:

- Accept typed parameters (no `any`, no raw `object`)
- Return typed promise (`Promise<User>`, not `Promise<any>`)
- Throw on non-2xx responses (never return `null`)
- Be plain async (no React, hooks, side effects)

```ts
// Good
export async function getUser(id: string): Promise<User> {
  return http.get(`/users/${id}`);
}

// Bad — untyped, swallows errors
export async function getUser(id: string) {
  try {
    return await fetch(`/users/${id}`).then((r) => r.json());
  } catch {
    return null;
  }
}
```

---

## Naming Conventions

| Operation      | Name                   |
| -------------- | ---------------------- |
| Fetch one      | `getUser(id)`          |
| Fetch list     | `listUsers(filters?)`  |
| Create         | `createUser(data)`     |
| Update full    | `updateUser(id, data)` |
| Update partial | `patchUser(id, patch)` |
| Delete         | `deleteUser(id)`       |

Use resource name, not verb. Prefix with noun (`getUser`, not `fetchUserById`).

---

## HTTP Methods

| Intent         | Method   |
| -------------- | -------- |
| Read           | `GET`    |
| Create         | `POST`   |
| Replace        | `PUT`    |
| Partial update | `PATCH`  |
| Delete         | `DELETE` |

Never use POST for reads or GET with request body.

---

## URL Structure

- Plural nouns: `/users`, not `/user`
- Max one level deep: `/users/:id/orders` fine; `/users/:id/orders/:orderId/items` not (flatten or query params)
- No verbs: `/users/:id/deactivate` → `PATCH /users/:id` with `{ active: false }`
- IDs in path, filters in query: `/users?role=admin&page=2`

---

## Error Handling

Services throw; hooks catch. Never swallow silently.

```ts
// Service: throws, never null
export async function deleteUser(id: string): Promise<void> {
  await http.delete(`/users/${id}`);
}

// Hook: catches, owns error state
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

Never use `console.error` for error handling. Never catch and re-throw without adding context.

---

## Response Shape

- Unwrap envelope in HTTP client, not in every service
- Return resource directly: `Promise<User>`, not `Promise<{ user: User }>`
- Lists return array or typed pagination: `Promise<User[]>` or `Promise<Page<User>>`

```ts
export async function listUsers(): Promise<User[]> {
  return http.get("/users");
}

export async function listUsers(page: number): Promise<Page<User>> {
  return http.get("/users", { params: { page } });
}
```

---

## TanStack Query

Use `@tanstack/react-query` for all data fetching/mutations. Do not use SWR.

**Reads — useQuery:**

```ts
export function useUser(id: string) {
  return useQuery({
    queryKey: userKeys.detail(id),
    queryFn: () => getUser(id),
  });
}
```

**Mutations — useMutation:**

```ts
export function useDeleteUser() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: deleteUser,
    onSuccess: () =>
      queryClient.invalidateQueries({ queryKey: userKeys.lists() }),
  });
}
```

**Query keys:** All keys as typed constants in `shared/constants/queryKeys.ts` — never inline strings.

```ts
export const userKeys = {
  all: () => ["users"],
  lists: () => ["users", "list"],
  detail: (id: string) => ["users", id],
};
```

**Rules:**

- Services throw; TanStack Query treats throws as failures
- Query keys in `shared/constants/queryKeys.ts` only (prevents stale-cache drift)
- Invalidate by family, not exact key (`userKeys.lists()`)
- No `useEffect` for refetch (use `refetch()` or `invalidateQueries`)
- `staleTime` at QueryClient level (per-hook overrides allowed if genuinely wrong)

---

## What Never Goes in a Service

| Thing                         | Where                                 |
| ----------------------------- | ------------------------------------- |
| useState, useEffect, hooks    | `hooks/`                              |
| Toast/notifications           | Component event handler               |
| Navigation/redirect           | Event handler or router hook          |
| Business logic beyond request | `utils/` or hook                      |
| Auth token injection          | `shared/services/http.ts` interceptor |
