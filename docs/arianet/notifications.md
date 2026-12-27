# Login notifications (email + SMS together)

After a successful sign-in or email-code verification, the Flutter app calls the Arianet Edge Function `notify-login` in the background. The function dispatches **both** the `email` and `sms` channels concurrently and logs every delivery. A failure never blocks login or gameplay.

Already applied to project `iwxyk92qjitkgz65rv3u`:

- `docs/arianet/notifications.sql` → `notification_providers`, `notification_events`, `notification_deliveries`
- `docs/arianet/functions/notify-login/index.ts` → deployed at `https://iwxyk92qjitkgz65rv3u.baas.arianet.app/functions/v1/notify-login` (`verify_jwt: true`)
- `app_name = ✨ قلمرو واژگان ✨`

## Provider-agnostic design

Flutter only knows `LoginNotifier` (`lib/features/cloud/domain/services/login_notifier.dart`) and calls the function. Providers are **rows in `notification_providers`**, not code:

| Column | Purpose |
|---|---|
| `channel` | `email` or `sms` |
| `name` | unique provider name per channel |
| `kind` | `platform_otp` (Arianet built-in Auth OTP, zero credentials), `generic_http` (any HTTP API), or `arianet_sms` (Arianet SMS product) |
| `enabled` | only enabled providers are used; highest priority (`priority` asc) wins per channel |
| `endpoint`, `method`, `headers`, `body_template` | request definition; placeholders `{{to}}`, `{{subject}}`, `{{message}}`, `{{short_message}}`, `{{app_name}}`, `{{email}}`, `{{phone}}`, `{{user_id}}`, `{{event}}` are rendered recursively |
| `secret_name` | name of a function secret; injected as `Authorization: Bearer <secret>` |
| `template_id` | used by `arianet_sms` as the approved template name/code |

`notification_events` selects which channels an event uses (`login` → `['email', 'sms']`). Adding a new event or channel is a config change, not a redeploy.

## Enabling delivery

Two `platform_otp` providers (`email` and `sms`, priority 200) are **enabled by default** and work immediately with no external credentials: they call `/auth/v1/otp` on the project endpoint, so the SMS is the branded `کد تأیید ✨ قلمرو واژگان ✨: …` sent through Arianet's Magfa line, and the email is a 6-digit code + link. These are a fallback: any `generic_http`/`arianet_sms` provider at priority 100 takes precedence as soon as it is enabled.

A platform SMS can only be sent when the account has a **confirmed phone number**. GoTrue sign-up accepts email OR phone (never both), so email accounts add a phone after sign-in via **Settings → Cloud Sync → Add phone for SMS alerts** (`PUT /auth/v1/user` then `POST /auth/v1/verify` with `type: phone_change`), which sends a 6-digit SMS code. A sign-in where no destination exists, or where Arianet's 1-per-minute / monthly quota is hit, is recorded as `skipped` and never fails login. Platform OTP counts toward Free plan quotas (10 SMS/month, 50 emails/month).

To switch to a dedicated transactional provider (recommended for production — avoids the shared mailer going to spam and raises SMS volume):

1. Store the provider credential as a function secret (panel **Functions → Secrets**, or `PUT /baas/v1/projects/221609743123/functions/secrets` with `{"secrets": {"EMAIL_PROVIDER_KEY": "...", "SMS_PROVIDER_KEY": "..."}}`). Secrets are write-only and never appear in Flutter.
2. Update the provider row via the SQL Editor or `POST /baas/v1/projects/221609743123/sql`.

Example — Resend for email:

```sql
update public.notification_providers
set enabled = true,
    endpoint = 'https://api.resend.com/emails',
    headers = '{"Content-Type":"application/json"}'::jsonb,
    body_template = '{"from":"Lexicon Realms <no-reply@yourdomain.com>","to":["{{to}}"],"subject":"{{subject}}","text":"{{message}}"}'::jsonb,
    secret_name = 'EMAIL_PROVIDER_KEY'
where channel = 'email' and name = 'default';
```

Example — Kavenegar for SMS:

```sql
update public.notification_providers
set enabled = true,
    endpoint = 'https://api.kavenegar.com/v1/{{api_key}}/sms/send.json',
    headers = '{}'::jsonb,
    body_template = '{"receptor":"{{to}}","message":"{{message}}","sender":"3000..."}'::jsonb,
    secret_name = 'SMS_PROVIDER_KEY'
where channel = 'sms' and name = 'default';
```

For Kavenegar the key is in the URL path, so set `endpoint` to `https://api.kavenegar.com/v1/<key>/sms/send.json` and leave `secret_name` empty, or use a provider that accepts the Bearer header. For Arianet's own SMS product, set `kind = 'arianet_sms'`, `secret_name = 'ARIANET_TOKEN'`, and `template_id` to an approved template containing `{message}` (≤40 characters, no links/phone numbers).

## Delivery log and security

```sql
select event, channel, provider, status, detail, created_at
from public.notification_deliveries
order by created_at desc limit 50;
```

- `notification_providers`, `notification_events`, and `notification_deliveries` have RLS enabled with **no** `anon`/`authenticated` grants — only the server-side function (service role) can read/write them.
- The function verifies the caller's JWT (`role = authenticated`, rejects anonymous) and reads `email`/`phone` from the JWT claims, never from client-supplied parameters.
- The function never returns provider secrets or throws on provider failure.
