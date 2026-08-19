# Deploying ikmc-api

This is a source-free handover: `dist\ikmc-api\` contains a self-contained
PyInstaller onedir build (`ikmc-api.exe` + a `_internal\` folder with all
dependencies, including the bundled EasyOCR model weights). No Python
install, no internet access, and no repo/git access are required on the
target machine.

## 1. Extract

Copy the whole `ikmc-api` folder (as received, zipped) to a permanent
location on the target machine, e.g.:

```
C:\Services\ikmc-api\
```

Keep `ikmc-api.exe` and its sibling `_internal\` folder together — don't
move the exe out on its own.

## 2. Configure `.env`

The build ships `.env.example` but never a real `.env` (no secrets are
baked into the bundle). Next to `ikmc-api.exe`:

```powershell
Copy-Item .env.example .env
notepad .env
```

`.env` supports:

```
HOST=0.0.0.0
PORT=3003
```

Both are optional — if `.env` is missing entirely, the app falls back to
`0.0.0.0:3003`.

## 3. Install as an NSSM service

Run from an elevated PowerShell prompt:

```powershell
nssm install ikmc-api-qatar "C:\API FOR SCANNING BUBBLESHEETS DO NOT DELETE\QatarApiDeployment\ikmc-api\ikmc-api.exe"
nssm set ikmc-api-qatar AppDirectory "C:\API FOR SCANNING BUBBLESHEETS DO NOT DELETE\QatarApiDeployment\ikmc-api"
nssm set ikmc-api-qatar AppStdout "C:\API FOR SCANNING BUBBLESHEETS DO NOT DELETE\QatarApiDeployment\service_stdout.log"
nssm set ikmc-api-qatar AppStderr "C:\API FOR SCANNING BUBBLESHEETS DO NOT DELETE\QatarApiDeployment\service_stderr.log"
nssm set ikmc-api Start SERVICE_AUTO_START
nssm start ikmc-api-qatar
```

`AppDirectory` matters: it's where `log.txt` and the per-request debug
images (`resized_image_*.jpg`, `gray_image_*.jpg`, `canny_image_*.jpg`) get
written, and where the app looks for `.env`.

## 4. Verify

```powershell
Get-Service ikmc-api
Invoke-WebRequest -Method Post "http://localhost:3003/process-file/?file_path=C:\path\to\some\image.jpg"
```

Check `service_stdout.log` / `service_stderr.log` in the app directory if
it doesn't respond — the same place uvicorn's startup line
(`Uvicorn running on http://0.0.0.0:3003`) will show up.

## Managing the service

```powershell
nssm restart ikmc-api
nssm stop ikmc-api
nssm remove ikmc-api confirm   # uninstall
```

## Notes

- The bundle never calls out to the network for OCR models — weights are
  staged under `_internal\easyocr_models\` at build time.
- Port 3003 must be free on the target machine before starting the
  service; if another process already owns it, NSSM will show the service
  stuck in a start/stop loop and `service_stderr.log` will show a
  `WinError 10048` bind failure.
