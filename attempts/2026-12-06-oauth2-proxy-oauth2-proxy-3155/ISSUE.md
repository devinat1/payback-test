# [Bug]: Cookie expiration should not be reset on session refresh

- URL: https://github.com/oauth2-proxy/oauth2-proxy/issues/3155
- Repository: oauth2-proxy/oauth2-proxy
- License (SPDX): MIT
- Pinned commit: 39ec0e19bae0c94c843a68bb1e99ae3166d0d4ed
- Issue: #3155

## Body

### OAuth2-Proxy Version

v7.11.0

### Provider

oidc

### Expected Behaviour

OAuth2 Proxy sometimes logs the following error:

```
Unable to refresh session: error refreshing tokens: unable to redeem refresh token: failed to get token: oauth2: "invalid_client" "Invalid authentication method for accessing this endpoint."
```

This error occurs when the refresh token is no longer valid and OAuth2 Proxy attempts to [redeem](https://github.com/oauth2-proxy/oauth2-proxy/blob/v7.11.0/providers/oidc.go#L151) it. While this behavior is expected and can often be safely ignored, we analyzed the issue to understand its cause in our production deployments.

The root cause is that the session cookie expiration is [reset on each refresh token redemption](https://github.com/oauth2-proxy/oauth2-proxy/blob/v7.11.0/pkg/middleware/stored_session.go#L233). This extends the cookie lifetime indefinitely, while the refresh token's lifetime remains fixed. The intended behavior, presumably, is to set the `OAUTH2_PROXY_COOKIE_EXPIRE` configuration to match the refresh token lifetime (-δt). This way, the user's session is refreshed as long as the cookie is valid, and re-authentication is required only when the session can no longer be refreshed.

The chart below illustrates the current behavior:

```mermaid
gantt
    title OAuth2 Proxy Session Lifetime
    dateFormat  YYYY-MM-DD HH:mm
    axisFormat  %H:%M

    section Session 1
    Session Cookie: active, 2025-08-12 08:31, 10h
    Access Token: refresh, 2025-08-12 08:31, 1h

    section Session 2
    Session Cookie: active, 2025-08-12 09:22, 10h
    Access Token: refresh, 2025-08-12 09:22, 1h

    section Session ...
    Session Cookie: active, 2025-08-12 12:45, 10h
    Access Token: refresh, 2025-08-12 12:45, 1h

    section Session N
    Refresh Attempt fails: vert, 2025-08-12 19:22, 1m

    section Refresh Token
    Refresh Token: active, 2025-08-12 08:31, 10h

```

I suggest changing the behavior to preserve the original cookie expiration time upon session refresh. This would result in the following behavior:

```mermaid
gantt
    title OAuth2 Proxy Session Lifetime
    dateFormat  YYYY-MM-DD HH:mm
    axisFormat  %H:%M

    section Session 1
    Session Cookie: active, 2025-08-12 08:31, 2025-08-12 18:30
    Access Token: refresh, 2025-08-12 08:31, 1h

    section Session 2
    Session Cookie: active, 2025-08-12 09:22, 2025-08-12 18:30
    Access Token: refresh, 2025-08-12 09:22, 1h

    section Session ...
    Session Cookie: active, 2025-08-12 12:45, 2025-08-12 18:30
    Access Token: refresh, 2025-08-12 12:45, 1h

    section Session N
    User needs to reauthenicate: vert, 2025-08-12 19:22, 1m

    section Refresh Token
    Refresh Token: active, 2025-08-12 08:31, 10h

```



### Current Behaviour

see above. 

### Steps To Reproduce

setup an oauth proxy with oidc provider and cookie store as backend. Make sure refresh tokens are used. 

### Possible Solutions

_No response_

### Configuration details or additional information

_No response_
