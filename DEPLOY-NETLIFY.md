# Fix Netlify deploy (when log says "Skipped")

If your deploy log shows **Building: Skipped**, **Deploying: Skipped**, that usually means:

**Netlify thinks nothing changed** — so it did not upload your new `index.html`.

Renaming the file on your PC is not enough if you use **GitHub + Netlify** (you must **push** to GitHub).

---

## Easiest fix: Drag & drop (no Git)

1. On your PC, open folder: `Documents\Pet Sitter Vault`
2. Check you see these files in that folder:
   - `index.html` (about 165 KB)
   - `netlify.toml`
3. In the browser go to: **https://app.netlify.com/drop**
4. Drag the **whole folder** onto the page (not just one file).
5. Wait until it says the site is live.

This always uploads fresh files.

---

## If your site is already on Netlify (connected to GitHub)

1. Put your project on GitHub (upload folder or use Git).
2. Make sure `index.html` is in the **root** of the repo (not only `PSV4.0.html.html`).
3. **Commit and push** — Netlify only sees what is on GitHub.
4. In Netlify: **Deploys** → **Trigger deploy** → **Clear cache and deploy site**.

### Publish settings (check once)

Netlify → your site → **Site configuration** → **Build & deploy** → **Build settings**:

| Setting | Value |
|---------|--------|
| Base directory | *(leave empty)* |
| Build command | *(leave empty)* |
| Publish directory | `.` or leave empty |

---

## OneDrive warning

If files show a **cloud icon** in File Explorer, they may not be fully on your PC.  
Right-click the folder → **Always keep on this device** — then deploy again.

---

## After a good deploy

The log should show something like:

- `Starting to deploy site from '.'`
- `X new files to upload` (X more than 0)
- `Site is live`

Then open your site URL — you should see the login screen.
