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
| `staticwebapp.config.json` | Azure Static Web Apps routing + headers. |
| `.github/workflows/azure-static-web-apps.yml` | CI/CD: deploys to Azure on every push to `main`. |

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

## Deployment (Azure Static Web Apps)

This repo deploys automatically to **Azure Static Web Apps** via GitHub Actions.

1. In the [Azure Portal](https://portal.azure.com), create a **Static Web App**
   (free plan), choose **Other** as the deployment source to get a **deployment token**.
2. In the GitHub repo: **Settings → Secrets and variables → Actions → New repository
   secret**, name it `AZURE_STATIC_WEB_APPS_API_TOKEN`, and paste the token.
3. Push to `main`. The workflow builds nothing (static files) and uploads the repo
   root, then publishes to your Azure URL (e.g. `https://<name>.azurestaticapps.net`).

Pull requests get their own temporary preview environment automatically.
