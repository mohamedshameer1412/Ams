# Secure Role-Based Authentication System (PHP, XAMPP + MariaDB)

## 1) Auth flow

1. **GET /login**
   - Render login form with CSRF hidden input.
2. **POST /login**
   - Validate CSRF token.
   - Look up user by username/email using prepared statement.
   - Verify password using `password_verify()`.
   - On success: regenerate session ID and write auth session object.
   - Redirect by role:
     - `Admin` -> `/admin/dashboard`
     - `Teacher` -> `/teacher/dashboard`
     - `Student` -> `/student/dashboard`
3. **Protected routes**
   - `AuthMiddleware` checks login state.
   - `RoleMiddleware` checks role authorization.
4. **POST /logout**
   - CSRF-protected endpoint.
   - Clear session data, invalidate cookie, destroy session.
   - Redirect to `/login`.
5. **Forgot password**
   - User submits email.
   - Generate secure random token, store only SHA-256 hash in DB with short expiry.
   - Send tokenized link (email integration layer).
6. **Reset password**
   - Validate token hash and expiry.
   - `password_hash()` new password.
   - Mark reset token used; invalidate old reset tokens.
   - Optional: force logout from all devices.

---

## 2) Session structure

Use namespaced session key (`$_SESSION['auth']`):

```php
$_SESSION['auth'] = [
  'user_id'   => 101,
  'role'      => 'Teacher',
  'login_at'  => 1735689600,
  'ip'        => '127.0.0.1',
  'ua'        => 'Mozilla/5.0 ...'
];
```

Additional secure keys:
- `$_SESSION['_csrf_token']`: random 64-hex token.
- Optional idle timeout and absolute timeout values.

Session hardening:
- `session.use_strict_mode=1`
- `session.use_only_cookies=1`
- `HttpOnly` cookie
- `SameSite=Lax` (or `Strict` for stricter behavior)
- `Secure` cookie in HTTPS
- `session_regenerate_id(true)` on login and privilege changes

---

## 3) Middleware logic

### AuthMiddleware
- Allow request only when `$_SESSION['auth']['user_id']` is present.

### GuestMiddleware
- Allow only unauthenticated users to access login/forgot/reset routes.

### RoleMiddleware
- Accept route parameter (`role:Admin`, `role:Teacher`, `role:Student`).
- Compare required role with `$_SESSION['auth']['role']`.
- Deny access (403) if mismatch.

### CsrfMiddleware
- On state-changing methods (POST/PUT/DELETE), validate token using `hash_equals()`.
- Reject request on missing/invalid token.

---

## 4) Database interaction pattern

### Patterns
- Use PDO prepared statements only.
- Keep SQL in repositories/services (avoid query strings in views).
- Wrap multi-step writes in transactions (`beginTransaction`, `commit`, `rollBack`).
- Store password hashes only (`password_hash()`); never plaintext.
- Store reset token hash only (`hash('sha256', token)`), never raw token.

### Core queries
- Login:
  - `SELECT user_id, password_hash, role_name ... WHERE username/email`.
- Forgot password:
  - Insert into `password_resets` (`token_hash`, `expires_at`, `requested_at`).
- Reset password:
  - Select latest valid reset token by `token_hash`.
  - Update `users.password_hash`.
  - Mark token `used_at`.

### Suggested auth tables
- `users` (already contains password hash + role link)
- `roles`
- `password_resets` (added)

---

## 5) Security checklist

- [x] Password hashing with `password_hash(PASSWORD_DEFAULT)`.
- [x] Password validation with `password_verify()`.
- [x] CSRF token generation + validation for state-changing requests.
- [x] Session fixation prevention with ID regeneration.
- [x] Secure cookie settings (`HttpOnly`, `SameSite`, `Secure` on HTTPS).
- [x] Role-based route middleware and least privilege.
- [x] Prepared statements (SQL injection prevention).
- [x] Token-hash storage for password reset links.
- [x] Expiring and single-use reset tokens.
- [x] Generic error messages for login/forgot-password (prevent account enumeration).
- [x] Server-side validation for all auth inputs.
- [x] Optional rate limiting / login throttling per IP+identity.
- [x] Audit logging for login, logout, reset events.
