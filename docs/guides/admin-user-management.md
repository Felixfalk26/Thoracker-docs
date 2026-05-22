# Admin user management

This API surface lets operators promote and demote Firebase users to administrators using either a Firebase UID or an email address. All admin-only routes require the `admin` custom claim to be `true` on the authenticated Firebase token, while the self-status route only requires the caller to be authenticated.

## Endpoints

### Check current caller's admin status

```
GET /api/users/me/admin-status
Authorization: Bearer <idToken>
```

Returns whether the authenticated caller currently has the `admin` claim set.

**Response body**

```json
{
  "uid": "abc123",
  "admin": true
}
```

### Check any user's admin status (admin-only)

```
GET /api/admin/users/{uidOrEmail}
GET /api/admin/users/{uidOrEmail}/admin-status
Authorization: Bearer <idToken with admin claim>
```

Provide either a Firebase UID or an email in `{uidOrEmail}`. Email lookups are resolved through the local user profile repository first and then via Firebase.

**Response body**

Same as the self-status endpoint.

### Grant admin (admin-only)

```
POST /api/admin/users/{uidOrEmail}/grant-admin
Authorization: Bearer <idToken with admin claim>
```

Promotes the specified user by setting the custom claim `admin: true`. The UID or email resolution rules above apply. On success the response mirrors the status payload with `admin` set to `true`.

### Revoke admin (admin-only)

```
POST /api/admin/users/{uidOrEmail}/revoke-admin
Authorization: Bearer <idToken with admin claim>
```

Removes the `admin` claim for the target user unless the UID matches the configured `app.admin.bootstrap-uid`, which is protected from revocation.

## Error handling

* `404 NOT_FOUND` — user cannot be resolved by UID or email.
* `409 CONFLICT` — attempting to revoke the bootstrap admin.
* `502 BAD_GATEWAY` — failures communicating with Firebase.
* `401 UNAUTHORIZED` — self-status called without authentication.

## Notes

* All admin routes live under `/api/admin/**` and are restricted by `SecurityConfig` to users with `ROLE_ADMIN` derived from the Firebase `admin` claim.
* The helper `UserIdentifierResolver` normalizes identifiers so callers can safely provide either a UID or an email address.
