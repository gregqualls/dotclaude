# Security awareness

Default mindset: every byte of user data is sensitive until proven otherwise. Some apps (Kinhold) deliberately store SSNs and medical info; treat every project that way and you will not be wrong twice.

## Always

- **Validate at boundaries.** Every HTTP input, file parse, third-party response, and user-supplied value gets validated before it enters the system. Trust nothing across the wire.
- **Authorize every request.** Authentication says who you are; authorization says what you can do. Do both, on every endpoint, every time. Default-deny, allow explicitly.
- **Scope by tenant.** Multi-tenant apps must enforce tenant scoping at the query layer. A missing `where('family_id', $user->family_id)` is a data breach waiting to happen. Prefer Policies, scopes, or row-level security so the safety is structural, not per-query.
- **Parameterize queries.** Never interpolate user input into SQL, shell, or any other string-evaluated language. Use the framework's binding mechanism.
- **Encrypt sensitive data at rest.** Vault contents, credentials, anything regulated. Use the framework's encryption, not hand-rolled crypto.
- **Keep secrets out of code and out of logs.** Secrets live in `.env` (or the platform's secrets manager). Never commit them. Never log them, even at debug. Hash and truncate before logging if you must reference them.

## Never

- **Echo user input into HTML without escaping.** No `v-html` with user data. No `innerHTML = ...`. Server-rendered output goes through the templating engine's escape, not raw concatenation.
- **Store passwords in any reversible form.** Hash with bcrypt, argon2, or the framework default. Never encrypt; never base64; never "obfuscated."
- **Roll your own auth, crypto, or session handling.** Use the framework. The bugs you write will be subtle and the attackers will not be.
- **Disable CSRF protection** to make a feature work. The feature is wrong; fix it.
- **Send sensitive data to third-party APIs without explicit consent.** Especially analytics, error trackers, and AI providers. Scrub PII at the boundary.

## Spot checks before merge

When reviewing a diff, scan for:

- New routes without auth middleware
- New controllers/queries that do not scope by tenant
- New models without `$fillable` or `$guarded`
- File uploads without size or MIME validation
- New `eval`, `exec`, `system`, `unserialize`, or string-evaluated SQL
- Any `dd($request->all())` or equivalent debug leak
- Any new dependency, especially deep transitive ones, get a license + maintenance check

## Reportable surface

If you discover an issue in someone else's code that touches the items above, raise it explicitly, do not file it as "minor." Security findings get their own row in the review table with `severity: BLOCK`.
