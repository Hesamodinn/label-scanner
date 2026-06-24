# Label Scanner

A browser-based shipping-label scanner that runs entirely on the device. Point a
phone camera at a parcel and it will:

- **Read the barcode live** (native `BarcodeDetector` with a ZBar-WASM fallback) and
  recognize the carrier from the tracking-ID format (UPS, FedEx, DHL, Canada Post,
  USPS, Purolator, Canpar, and more).
- **Auto-detect the white label** in the frame and highlight it.
- Fall back to **manual ROI selection** + **OCR** (Tesseract.js) when no barcode is found.

When a tracking ID is recognized, a large confirmation overlay shows the carrier and
ID, and the user can **Confirm** or **Redo**.

## Installable PWA

The app is a Progressive Web App: it can be installed to a phone or desktop home
screen and launches full-screen like a native app.

- `manifest.json` — app name, icons, and `display: standalone`.
- `sw.js` — service worker that precaches the app shell (instant launch + offline)
  and runtime-caches the OCR/barcode libraries after first online use.
- On Android/desktop Chrome/Edge an **Install** button appears in the header; on iOS
  use Safari's **Share → Add to Home Screen** (camera in standalone needs iOS 16.4+).

## Project layout

| File | Purpose |
|------|---------|
| `index.html` | The entire app (HTML, CSS, JS — no build step). |
| `serve.py` | Local HTTPS dev server (camera APIs require a secure context). |
| `deploy/nginx-scanner.conf` | nginx site config for `packet.droplab.co`. |
| `.github/workflows/deploy-vm.yml` | CI/CD: rsyncs static files to the GCP VM on every push to `main`. |

## Run locally

The camera and `BarcodeDetector` APIs require HTTPS (or `localhost`). A self-signed
HTTPS server is included:

```bash
python serve.py
```

Then open `https://<your-computer-ip>:5443/index.html` on a phone on the same
Wi-Fi network and accept the self-signed certificate warning.

> `cert.pem` / `key.pem` are local-only dev certs and are git-ignored. Generate your
> own with:
> ```bash
> openssl req -x509 -newkey rsa:2048 -nodes -keyout key.pem -out cert.pem -days 365 -subj "/CN=localhost"
> ```

## Deployment (GCP VM + nginx)

The app is served by **nginx** on a GCP VM at **https://packet.droplab.co** (HTTPS via
Let's Encrypt / certbot). Static files live in `/var/www/label-scanner/`.

Every push to `main` triggers `.github/workflows/deploy-vm.yml`, which `rsync`s the
static files (`index.html`, `manifest.json`, `sw.js`, `icons/`) to the VM over SSH.

### One-time setup

A dedicated SSH deploy key authorizes the GitHub runner to reach the VM. Add the
**private key** as a repo secret:

1. GitHub repo → **Settings → Secrets and variables → Actions → New repository secret**.
2. Name: `VM_SSH_KEY`, value: the contents of the private key (`~/.ssh/packet_deploy`).

The host and user (`hesam@35.202.156.138`) and web root are set in the workflow `env`.
Trigger a deploy with a push to `main` or via **Actions → Deploy to VM → Run workflow**.

### Manual deploy (no CI)

If GitHub Actions is unavailable (e.g. billing on a private repo), deploy directly
from your machine with the same deploy key:

```powershell
.\deploy.ps1
```

This `scp`s the static files to the VM web root. Requires the `~/.ssh/packet_deploy`
key (already authorized on the VM).
