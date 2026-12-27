# Arianet Auth email setup for Lexicon Realms

These are **panel settings** in the Arianet BaaS console. They cannot be changed from Flutter — the app only sends `email` and `password` to `/auth/v1`. All issues you saw (host name in the email, spam, 404 on confirmation, missing resend) come from the project's Auth email configuration.

Project: `https://iwxyk92qjitkgz65rv3u.baas.arianet.app`

## 1. App name and sender name

**Auth → Policyها (Policies) → تنظیمات حساب (Account settings)**

- **نام برنامه (App name):** `Lexicon Realms` — **currently applied** to project `iwxyk92qjitkgz65rv3u` via `PUT /baas/v1/projects/221609743123/auth/settings`. Must stay **ASCII/Latin**: `Lexicon Realms` renders correctly in platform SMS (`کد تأیید Lexicon Realms: …`), while both `✨ قلمرو واژگان ✨` and `قلمرو واژگان` fell back to "Arianet" (Arianet's SMS sender cannot render non-ASCII `app_name`). To show Persian in SMS, use the account SMS product with approved custom template `lr_otp` (requires wallet top-up).
- **زبان پیام‌ها (Language of messages):** fa

`app_name` **does** control platform SMS wording: `کد تأیید {نام برنامه}: <code>\nاین کد تا ۵ دقیقه معتبر است. آن را به کسی ندهید.` The first test SMS said "Arianet" only because it was sent immediately after the first `app_name` update before Arianet propagated the setting to the SMS sender (a few seconds). With `app_name = ✨ قلمرو واژگان ✨` and `sms_source: platform` (the live config), SMS arrives as `کد تأیید ✨ قلمرو واژگان ✨: …` and uses the Free plan's 10 SMS/month quota.

An account-SMS template `lr_otp` (id `137`) was also created and approved, but the account wallet balance is 0 IRR, so `sms_source: account` returns `500 sms_send_failed`; the project is kept on `sms_source: platform` until a top-up is desired.

**Auth → ایمیل (Email) → SMTP اختصاصی (Your own SMTP)**

- **فرستنده (نشانی و نام / Sender address and name):** e.g. `Lexicon Realms <no-reply@yourdomain.com>`
- Send a **test email** before saving, then save.

Without your own SMTP, the `From` display name comes from Arianet's shared mailer (the project host / Arianet), not the app name. Custom SMTP is the only way to make the `From` header literally say `Lexicon Realms`.

## 2. Emails going straight to spam

Arianet's default mailer sends from a shared domain and shared IP, so Gmail/Yahoo/Gmail-like providers often classify confirmation mail as spam. There is no app-side fix and no header the Flutter app can set.

**Production fix:** custom SMTP (same section as above) from a domain you own, with DNS records configured:

- `SPF` TXT record authorizing your SMTP provider
- `DKIM` CNAME/TXT records from your SMTP provider
- `DMARC` TXT record (`p=none` to start, then `p=quarantine`)

Providers that work well from Iran or internationally: your own mail server, Brevo, Mailgun, Resend, Zoho Mail, or a transactional SMTP service. Bonus: **emails sent via your own SMTP do not count against the Free plan's 50 emails/month**.

**While testing before SMTP is configured:**

- Check the Spam folder and mark the message as "Not spam".
- Or confirm test accounts manually: **Auth → Userها → open the user → تأیید دستی ایمیل (Confirm email manually)**.

## 3. The 404 on the confirmation link

**Auth → URLها (URLs)**

- **آدرس برنامه (Site URL)** currently defaults to `https://iwxyk92qjitkgz65rv3u.baas.arianet.app` — the project root returns **404** because there is no webpage hosted there. Clicking any email link (confirmation, magic link, password recovery) lands on that 404 page even when the server already confirmed the account.
- Set **Site URL** to a real page. On the Free plan you get 1 **Site** (`<site>.site.arianet.app`); Arianet automatically allows project Sites and their custom domains as redirect targets, so no extra allowlist entry is needed. A minimal static page saying "Email confirmed — you can return to Lexicon Realms" is enough.
- **آدرس‌های مجاز بازگشت (Allowed redirect URLs):** one per line if you use another page or a custom app scheme (e.g. `lexiconrealms://callback` must be listed exactly).

The app now confirms accounts **inside the app with a 6-digit code**, so the confirmation link is no longer required for sign-up. Password recovery emails still use Site URL — fix it for those.

## 4. Put the 6-digit code into the confirmation email

**Auth → ایمیل (Email) → قالب سفارشی (Custom templates) → تأیید ثبت‌نام (Sign-up confirmation)**

Arianet's default confirmation email is link-only. The app asks for a 6-digit code, so replace the sign-up confirmation template with one that includes `{{ .Token }}` (Go template; values are escaped automatically). Use the panel's **پیش‌نمایش (Preview)** before saving.

**Subject:** `Confirm your Lexicon Realms account`

```text
Welcome to Lexicon Realms!

Your 6-digit confirmation code is:

{{ .Token }}

Enter this code in the app to activate your account. The code is valid for 5 minutes.

If you did not create this account, you can ignore this email.
```

**Persian version (if you keep Persian messages):**

**موضوع:** `تأیید حساب Lexicon Realms`

```text
به Lexicon Realms خوش آمدید!

کد تأیید ۶ رقمی شما:

{{ .Token }}

این کد را در برنامه وارد کنید تا حساب شما فعال شود. اعتبار کد ۵ دقیقه است.

اگر شما این حساب را نساخته‌اید، می‌توانید این ایمیل را نادیده بگیرید.
```

You can also keep the link as a fallback:

```text
Or confirm by link: {{ .ConfirmationURL }}
```

The app verifies the code with `POST /auth/v1/verify` and `{"type": "email", "email": "...", "token": "......"}`. This confirms the signup token (`confirmation_token`) and **preserves the password** the user chose. Do not use `/auth/v1/otp` to confirm password accounts: GoTrue clears an unconfirmed password when verifying a magic-link/recovery token.

Optionally do the same for **بازیابی رمز (Password recovery)** with `{{ .Token }}` if you later add code-based password reset.

## 5. Resend confirmation email

Implemented in the app:

- After sign-up, the dialog switches to **Confirm your email** with a 6-digit code field and a **Resend confirmation email** button.
- If sign-in returns `email_not_confirmed`, the same **Resend confirmation email** button and **Enter confirmation code** action appear under the error.
- Resend calls `POST /auth/v1/resend` with `{"type": "signup", "email": "..."}`, which regenerates the code and sends a new confirmation email.
- Arianet enforces **one email per recipient per 60 seconds** (`429 over_email_send_rate_limit`). The app shows a live countdown and reads the wait time from the server message.
- On the Free plan, Arianet's mailer allows **50 emails/month** (`429 email_limit_reached`). Custom SMTP removes that cap.

## 6. Quick verification checklist

1. Set App name = `Lexicon Realms`, configure custom SMTP (or confirm test users manually).
2. Set Site URL to a real page so links no longer 404.
3. Save the custom sign-up confirmation template containing `{{ .Token }}`.
4. In the app: create an account → check inbox (and Spam) → enter the 6-digit code → signed in and sync runs.
5. Log out → sign in with the same password; no `email_not_confirmed` error.
6. On a fresh sign-in where the email never arrived, tap **Resend confirmation email** → new code arrives → enter it → signed in.
