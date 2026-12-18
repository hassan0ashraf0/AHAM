# Security controls

- Passwords are stored as PBKDF2-HMAC-SHA256 hashes with per-password random salts and 260,000 iterations. Plaintext passwords are never stored.
- Session cookies are HMAC-signed, `HttpOnly`, `SameSite=Lax`, and marked `Secure` on HTTPS. A server-side session registry supports expiry and revocation. Login, logout and password changes rotate session identifiers and CSRF tokens.
- All state-changing POST routes require a CSRF token.
- Admin routes check the authenticated user's database role on the server.
- SQL uses bound parameters; request strings are not concatenated into SQL values.
- Jinja2 HTML autoescaping is enabled.
- Product image uploads accept only JPEG, PNG and WebP signatures, enforce a 5 MB limit, use generated filenames and store files outside the database.
- Main-image URLs are restricted to HTTP(S) or the application's local upload directory. Source-page links and gallery URLs must use HTTP(S).
- Security response headers include `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy` and a restrictive `Permissions-Policy`.
- Database credentials are not required because SQLite is file-based. `SECRET_KEY` is loaded from `.env`/environment; the example value must be replaced before deployment.
- Simulated card checkout never requests or stores card numbers.

## Production hardening still required

Deploy behind HTTPS and a production WSGI server, set a strong secret, rotate the demo admin password, configure secure backups and file permissions, add rate limiting and monitoring, and integrate a PCI-compliant payment provider if real payments are introduced.
