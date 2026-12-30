# ADR-0012 Web staff recovery

The existing single staff account can generate a recovery code while signed in and after confirming its current passphrase. The app shows the code once and stores only its digest in an additive singleton table. Generating another code invalidates the previous one. This works without a mail or messaging service.

A recovery code can reveal the username or reset the passphrase and reveal the username. Either action consumes the code atomically. A passphrase reset also revokes all staff sessions and requires normal sign-in. Recovery shares the sign-in request limit and same-origin checks. Staff must save a new code after using one. Accounts created before the update keep their existing credentials and can generate a code on their next sign-in. Accounts without an issued code still require authorized operator recovery.

A full database restore can restore an older recovery digest along with the old account state. After restoring a backup or resetting a password directly as an operator, invalidate any restored recovery code and active sessions. An office JSON backup carries no staff credentials or recovery code. Rolling back the application code leaves the additive table in place and retains the current passphrase.

## Optional email recovery

The operator configures a single trusted staff recovery inbox and a Gmail sender. Requests return the same response for every submitted email address, and only a request matching the configured inbox can dispatch a message. SQLite limits link issuance to once per minute and stores only a digest, the configured address, and issuance and expiry metadata. The one-time link expires after 30 minutes and carries its token in the URL fragment. The sign-in page removes the fragment after reading it. Link redemption uses the existing recovery endpoint and resets or reveals the username according to the selected task. A passphrase reset invalidates both recovery methods and active sessions. Operators should also invalidate stored email links after a backup restore or direct password reset. Office JSON does not carry email configuration, credentials, or links.
