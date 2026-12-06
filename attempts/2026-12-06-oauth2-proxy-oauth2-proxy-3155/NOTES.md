# oauth2-proxy #3155 — preserve cookie expiration on session refresh

## Problem

On each refresh-token redemption, `stored_session.refreshSession` called `CreatedAtNow()`, and providers overwrote `CreatedAt`/`ExpiresOn`. Cookie saves re-signed with the new timestamp and set `Max-Age` to the full `cookie_expire`, so the session cookie lived longer than the refresh token.

## Approach

- Track refresh timing with new `RefreshedAt` on `SessionState`; `needsRefresh` uses `RefreshAge()` instead of resetting `CreatedAt`.
- On successful refresh, call `RefreshedAtNow()` only.
- Cookie store (and persistence ticket) set browser `Max-Age` from `CookieRemainingLifetime()` (based on login `ExpiresOn` or `CreatedAt + cookie_expire`).
- OIDC, Entra, Google, and Azure refresh paths update tokens only; they no longer reset session cookie lifetime fields.

## Tests

```text
go test ./pkg/apis/sessions/... ./pkg/middleware/... ./pkg/sessions/cookie/... ./providers/... -count=1
```

All passed in this environment (no Docker). Full repo test suite not run (time-boxed).

## Upstream fit

Mirrors reporter expectation: cookie/session end time fixed at login; access tokens refresh until cookie expiry or refresh token invalid.