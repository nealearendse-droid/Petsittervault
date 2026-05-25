# Pet Sitter Vault — Login & Sitter Links Setup

Your app now supports **private owner accounts** and **read-only sitter links** via Supabase.

## 1. Supabase database

1. Open [Supabase Dashboard](https://supabase.com/dashboard) → your project → **SQL Editor**.
2. Paste and run the full contents of `supabase/schema.sql`.

This creates:

- `vaults` — one private vault per owner (JSON data)
- `sitter_links` — unique tokens for pet sitters
- Secure functions so sitters can **read** the vault and **update tasks only** (no login)

## 2. Enable email/password auth

1. Supabase → **Authentication** → **Providers** → **Email** → enable.
2. For testing, you can disable “Confirm email” under **Authentication** → **Settings** (optional).

Owners sign in with **email + password** (email acts as username).

## 3. Add API keys to the app

In `PSV4.0.html.html` (and `index.html` if you use that on Netlify), find:

```javascript
const SUPABASE_URL = 'YOUR_SUPABASE_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
```

Replace with values from **Project Settings** → **API** (Project URL + `anon` `public` key).

## 4. Enable video uploads (optional but recommended)

1. Supabase → **SQL Editor** → **New query**
2. Paste and run everything in `supabase/storage.sql`
3. This creates a **vault-videos** bucket so owners can upload clips from their phone

## 5. Deploy on Netlify

- Publish `index.html` as your site entry (copy from `PSV4.0.html.html` after configuring Supabase).
- `netlify.toml` is included for a simple static deploy.

Redeploy after changing Supabase keys.

## How it works

| Role | Access |
|------|--------|
| **Owner** | Signs in → full edit → data saved to Supabase |
| **Pet sitter** | Opens link like `https://yoursite.netlify.app/?sitter=abc123...` → sees entire vault → can check off schedule, trip tasks, health snapshot, emergency checkboxes → **cannot** edit profile, handover, quirks, etc. |

### Share a sitter link

1. Owner signs in and fills the vault.
2. Click **Share Vault** → **Sitter link** (recommended).
3. Copy the URL and send it (WhatsApp, SMS, email).

Each click creates a **new** link. Revoke old links in Supabase → `sitter_links` → set `revoked = true` if needed.

## Troubleshooting

- **“Configure Supabase”** — URL/key not set in the HTML file.
- **Sitter link invalid** — token wrong, SQL not run, or link revoked.
- **Sign up email** — check spam; or disable email confirmation in Supabase for testing.

Support: support@vurapet.co.za
