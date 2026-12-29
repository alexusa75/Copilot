# Brand Kit Importer: admin and security

This page is for IT and security reviewers. It describes what Brand Kit Importer 0.3.0 runs, what it connects to, what it stores and how to control it. For installation and use, see the [customer guide](customer-guide.md).

## Summary

- Brand Kit Importer is a local web app. A Node.js program serves one page on `127.0.0.1` (this computer only), and the user works in that page in a web browser.
- It signs in the way a user signs in to Brand Kit on the web: in Microsoft Edge or Google Chrome, on Microsoft's own sign-in pages, so your Microsoft Entra ID policies (multifactor authentication, Conditional Access, session lifetime) apply. There is no app registration, client secret, admin consent or Microsoft Graph permission.
- It has the same access as the signed-in user in the Brand Kit web app and in SharePoint, and nothing more. It reads only the SharePoint folders the user enters, and changes only the Personal Brand Kit the user chooses, after the user confirms the import plan.
- It needs no administrator rights and adds no services, registry entries, scheduled tasks, browser extensions, automatic updates or telemetry. The app is one folder. The optional [installers](#the-installers) copy that folder to the user's own folder, add shortcuts and, only when they are missing, install a browser and (on Linux) one system library.
- It is a community tool, not a Microsoft product, provided as is. It uses the same private web endpoints as the Brand Kit web app, which Microsoft can change without notice.

## What is in the package

| Path | What it is |
|---|---|
| `Start Brand Kit Importer.cmd` (Windows), `Start Brand Kit Importer.command` (macOS), `start.sh` (Linux) | A short, readable script that runs `runtime/node` (or the installed `node` in the any-OS package) with `app/dist/main.js`. |
| `runtime/` | The Node.js runtime: the official build from nodejs.org, unmodified, checked against the Node.js project's published SHA-256 checksums when the package was built. Not in the any-OS package. |
| `app/dist/` | Brand Kit Importer itself: plain JavaScript compiled from the TypeScript source, not minified. |
| `app/node_modules/` | Two open-source packages: `playwright-core` (Apache-2.0, by Microsoft) starts Microsoft Edge or Google Chrome for the sign-in, and `zod` (MIT) checks data. Brand Kit Importer uses only `playwright-core`'s browser-launch API; the package also contains Playwright's own developer tools (command-line and AI-agent tools), which are never started. |
| `docs/`, `README.txt`, `THIRD-PARTY-NOTICES.txt` | Documentation and the licenses of the third-party software. |

There are no native modules and no binaries other than the Node.js runtime. The app's JavaScript is not minified, so it can be read and reviewed in the package.

The packages include Node.js 26.15.1 (LTS). On Linux, it needs glibc 2.28 or later and the system libraries `libatomic.so.1` and `libstdc++.so.6`; `start.sh` explains how to install libatomic when it is missing.

Every download has a SHA-256 checksum in `SHA256SUMS.txt`, next to the downloads.

## The installers

The installers on the [Brand Kit Importer page](https://github.com/alexusa75/Copilot/tree/master/BrandKit) are readable scripts: `Install-BrandKitImporter.ps1` for Windows (started by `Install Brand Kit Importer.cmd`), and `install.sh` for macOS and for Linux. They are optional: the package can also be extracted by hand.

| | Windows | macOS | Linux |
|---|---|---|---|
| App folder | `%LOCALAPPDATA%\Programs\Brand Kit Importer` | `~/Applications/Brand Kit Importer` | `~/.local/share/brandkit-importer` |
| Shortcuts | Start menu and desktop | `~/Applications/Brand Kit Importer.app`, which opens the Start file in Terminal | `~/.local/share/applications/brandkit-importer.desktop` |
| If there is no Microsoft Edge or Google Chrome | Microsoft Edge, with winget | Google Chrome from `dl.google.com`, only if it is signed by Google | Google Chrome from `dl.google.com`, with apt or dnf |
| If libatomic is missing | Not needed | Not needed | `libatomic1` or `libatomic`, with apt or dnf |

- They list everything they will install and change nothing until the user agrees. `-Yes` (Windows) or `--yes` (macOS and Linux) skips the question, for unattended use; it also accepts the browser's license terms if a browser has to be installed.
- They run as the user, without administrator rights. Only a missing browser on Windows (winget can ask for elevation) and missing system packages on Linux (`sudo`) need them.
- They download the package over HTTPS from the GitHub release. The SHA-256 of each package is written in the installer, so a package that is not the expected one is refused. A package placed in the same folder as the installer is used, after the same check, instead of downloading it.
- They connect to `github.com` and `release-assets.githubusercontent.com` for the package, `raw.githubusercontent.com` for `install.sh`, and `dl.google.com` or the winget sources only to install a missing browser. The line for macOS and Linux saves `install.sh` in the home folder (`~/brandkit-setup.sh`) and runs it from there; the file is not needed afterwards. The Windows installer uses the Windows proxy settings; the others use the `https_proxy` variable.
- The Windows installer runs with `-ExecutionPolicy Bypass`, which applies to that one process and does not change the computer's policy. It does not run where Group Policy allows only signed scripts, and it stops where PowerShell runs in Constrained Language Mode. Use the package by hand there.
- To update, they replace the app folder, after checking that the app is not running. If the new version cannot be put in place, the earlier one is put back. The sign-in, settings and import records are in the data folder and are kept. The app never updates itself: **Get updates** on its page is only a link to the Brand Kit Importer page.
- On macOS, `install.sh` removes the mark for downloaded files (`com.apple.quarantine`) only from a package that someone downloaded with a web browser and saved next to it, after its checksum matched. Packages it downloads itself do not have that mark.

## Code signing and application control

- The Node.js runtime is the Node.js project's own build, not modified, so its signature stays valid: on Windows, `node.exe` has an Authenticode signature by OpenJS Foundation; on macOS, `node` is signed with the Developer ID "Node.js Foundation (HX7739G8FX)". Linux binaries are not code-signed; the checksums are the check there.
- The installers, the Start files and the JavaScript are not code-signed. Windows (SmartScreen and the downloaded-file warning) and macOS (Gatekeeper) ask the user to confirm the first time, as described in the customer guide.
- Application control policies (App Control for Business, AppLocker or similar) may block `runtime\node.exe` in a user folder, or the Start file. To allow Brand Kit Importer, allow `node.exe` by its publisher signature or file hash, or place the extracted folder in a location your policy already allows. The folder can be read-only for users: Brand Kit Importer writes only to its data folder.

## How it runs

1. The Start file runs `node --use-system-ca app/dist/main.js`. `--use-system-ca` makes Node.js trust the certificate authorities in the operating system's certificate store, so networks that inspect TLS traffic with a root certificate deployed to the computer work.
2. Brand Kit Importer starts an HTTP server on `127.0.0.1`, on a free port. It never listens on any other network interface, so other computers cannot connect to it.
3. It opens `http://127.0.0.1:<port>/?k=<key>` in the default browser. The key is 32 random bytes, new for every start. The page exchanges it for an `HttpOnly`, `SameSite=Strict` cookie and removes it from the address.
4. Every request must name the host `127.0.0.1:<port>` or `localhost:<port>`, which blocks DNS rebinding. Every API call needs the cookie. Changes must be `POST` requests with a JSON content type, a custom header and, when the browser sends one, a same-origin `Origin` header, which blocks requests from other web pages. Request bodies are limited to 64 KB.
5. The page is served with a strict Content Security Policy (only scripts and styles that carry a per-response nonce, no external resources, no forms, no framing), `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer` and `Cache-Control: no-store`.
6. The only address that works without the key is `/ping`, which answers `brandkit-importer` so that a second start can find the running one and open its page instead of starting another copy.
7. It runs until the user selects Quit on the page, closes its window or presses Ctrl+C. While an import runs, Quit and Ctrl+C ask for confirmation first; the import is then paused and can be resumed at the next start.

On a computer shared by several users, other signed-in users can reach the port on `127.0.0.1` but cannot use it without the key. The key is in `instance.json` in the user's own data folder (created with permission `0600` on macOS and Linux, and protected by the user profile's permissions on Windows) while Brand Kit Importer runs.

## Sign-in and access

- On **Connect**, Brand Kit Importer starts Microsoft Edge or Google Chrome, installed on the computer, through `playwright-core`, with a dedicated profile folder (`profile` in the data folder). It opens Brand Kit (`https://copilot.cloud.microsoft/create/brandkit`) with the account entered on the page as the sign-in hint (`login_hint`). The first time, the window is visible and the user signs in on Microsoft's own pages. Brand Kit Importer never sees or stores passwords, and never reads the user's everyday browser profiles, cookies or saved passwords.
- It first tries to sign in in a hidden window, which succeeds when the profile already has a session. The account hint keeps Windows single sign-on from signing in another account there (for example Chrome with the `CloudAPAuthEnabled` policy on an Entra-joined PC). The hidden window never shows a Windows Security passkey prompt: passkey requests in it are answered by a virtual WebAuthn environment with no keys. When it reaches a sign-in page that needs the user, it gives up after about 10 seconds and the visible window opens.
- When Brand Kit has loaded, Brand Kit Importer reads the access token the Brand Kit web app sends to its service (`designerapp.officeapps.live.com`), keeps it in memory only, and closes the browser. It then calls that service directly, with the user's own rights. Before the token expires (about every 40 minutes), it gets a new one the same way, in a hidden browser window. If that needs the user during an import, it goes on with the token it has for as long as Brand Kit accepts it (up to 85 minutes), and then opens a visible sign-in window. If the user does not sign in there in time, the import pauses.
- For SharePoint, it opens the folder's site in the same profile, hidden, and keeps the resulting SharePoint session cookies in memory to call the SharePoint REST API of that site. It only reads: folders, columns, file information and field values. It does not download the files: Brand Kit copies each file from SharePoint itself.
- It imports only the file types Brand Kit accepts (images: PNG, JPEG and SVG; icons: PNG and SVG), up to Brand Kit's size limits (50 MB; SVG icons 10 MB), judged from each file's name, type and size in SharePoint, the way Brand Kit's own SharePoint file picker judges them. Because it does not open the files, the content of SVG files is checked by Brand Kit itself, which refuses SVG files that contain scripts or other unsafe content, or more than 100,000 elements.
- SharePoint starts its Microsoft sign-in with redirects, so its sign-in cannot be opened for an account the way the Brand Kit address can. Brand Kit Importer therefore adds the Brand Kit account as `login_hint` to the browser's own requests for the Microsoft sign-in page, through Chromium's request interception (the DevTools protocol `Fetch` domain). This applies only to page requests to `login.microsoftonline.com` and `login.microsoft.com` in that tab; nothing else is changed, and the browser follows SharePoint's redirects and keeps its cookies itself. It accepts the SharePoint session only when the page reports a signed-in user, and that user must be the Brand Kit account (error `SHAREPOINT_ACCOUNT_MISMATCH`). When SharePoint refuses the sign-in, the error `SHAREPOINT_SIGN_IN_FAILED` gives the account and reason SharePoint showed. When the hidden attempt needs the user, a visible SharePoint sign-in window opens for the same account (up to 5 minutes).
- Brand Kit Importer can call only these Brand Kit service actions: `GetFeatureContext`, `GetAllKits`, `GetKit`, `GetAssetMetadata`, `GetEnterpriseAssetMap`, `UploadAsset`, `IncludeAsset`, `UpdateAsset` and `ExcludeAndDeleteAsset`. It uses the last one only to delete the temporary "index refresh probe" image that it uploaded itself to make Brand Kit rebuild its index.
- The sign-in profile keeps the Microsoft sign-in cookies, like any browser profile, so later starts sign in without a prompt for as long as your session policies allow. **Sign out and sign in again** on the page, `reset --yes`, or deleting the `profile` folder removes them.
- Brand Kit Importer closes its browser after each step, and a browser that starts again drops its session (not saved) cookies, which is how a sign-in without "Stay signed in" ends. So while Brand Kit Importer runs, it keeps the session cookies of its own browser for the Microsoft sign-in hosts (`login.microsoftonline.com`, `login.microsoft.com`, `login.windows.net`) and the SharePoint sites in memory, and gives them back to its browser when it starts it again. One sign-in at **Connect** then covers SharePoint and the token renewals. Brand Kit Importer never writes these cookies anywhere; they are discarded on **Quit**, **Sign out and sign in again**, or when the page connects as another account.
- The page checks that the signed-in account and tenant are the ones the user entered (errors `ACCOUNT_MISMATCH` and `WRONG_TENANT`). To allow only your own tenant on a computer, set `BRANDKIT_TENANT_ID` (see [Settings](#settings)).
- If your Conditional Access policies require a compliant or registered device, the sign-in browser must be able to present the device's identity, as for any browser sign-in to Microsoft 365. Test this with a pilot user.

## Network and proxy

| Destination | Connected from | Why |
|---|---|---|
| `127.0.0.1` (a free port) | Node.js and the user's browser | The Brand Kit Importer page and its local API. |
| `login.microsoftonline.com` | Node.js | Finds the tenant ID from the account's domain (the public OpenID configuration document; no sign-in). |
| `designerapp.officeapps.live.com` | Node.js | The Brand Kit service: list kits, import files, write tags and descriptions, read the Brand Kit index. |
| `<tenant>.sharepoint.com` | Node.js | Reads folders, columns, file information and field values. |
| Microsoft sign-in, `copilot.cloud.microsoft`, `<tenant>.sharepoint.com` and whatever the Brand Kit web app loads | The sign-in browser | The sign-in and loading Brand Kit and the SharePoint site, as in any browser. |

Brand Kit Importer contacts nothing else. It does not download browsers or packages, check for updates or send telemetry. When a request gets no answer, or Brand Kit answers that it is busy, it is repeated up to 4 times with growing pauses. All connections use HTTPS, except the local page on `127.0.0.1`.

**Proxy servers.** The sign-in browser uses the computer's proxy settings, like Microsoft Edge or Google Chrome normally do. The Node.js connections in the table go directly to the internet by default. If your network allows internet access only through a proxy server, set these environment variables for Brand Kit Importer:

- `HTTPS_PROXY=http://proxy.contoso.com:8080` (the proxy address; `NO_PROXY` lists hosts to reach directly)
- `NODE_USE_ENV_PROXY=1` (makes Node.js use them)

Proxy auto-configuration (PAC) files are not supported for the Node.js connections, and neither are proxies that require Windows (NTLM or Kerberos) authentication. If your TLS inspection certificate is not in the operating system's certificate store, set `NODE_EXTRA_CA_CERTS` to a PEM file that holds it.

## Data stored on the computer

Everything is in one data folder per user: `%LOCALAPPDATA%\BrandKitImporter` on Windows, `~/Library/Application Support/BrandKitImporter` on macOS and `~/.local/state/BrandKitImporter` (or `$XDG_STATE_HOME/BrandKitImporter`) on Linux. `BRANDKIT_HOME` moves it. These locations are not synchronized by OneDrive or roaming profiles by default.

| Item | Contents | Sensitivity |
|---|---|---|
| `profile/` | The sign-in browser profile: Microsoft sign-in, Brand Kit and SharePoint cookies. | Like a signed-in browser profile. Removed by Sign out. |
| `import-config.json` | Saved settings: account (UPN), tenant ID, kit name and ID, SharePoint folder addresses, column names, the choices for each folder, and the batches. | No secrets. |
| `imports/<id>.jsonl` | The progress of the last import into each Brand Kit, so it can be resumed: account, kit, file names, SharePoint drive and item IDs, names in Brand Kit, tags, description text, Brand Kit asset IDs and results. **Clear progress and start over** on the page, or another import into the same kit, deletes it. | No file contents and no tokens. |
| `imports/kit-<hash>.lock` | Only while an import runs: keeps a second copy of the app from importing into the same kit. | Process number only. |
| `operations/<id>.json` | Import records of versions before 0.3.0, with the same kind of data. Deleted once the files they left half done are finished, or when the progress is cleared. | No file contents and no tokens. |
| `instance.json` | Only while it runs: the local address and the key of the running page. | Deleted when Brand Kit Importer stops. |

Access tokens are kept in memory only and are never written to disk. There are no log files: messages appear only in the Brand Kit Importer window.

## What Brand Kit Importer changes

- **SharePoint:** nothing. It only reads.
- **Brand Kit:** only the Personal kit chosen on the page, and only after the user confirms. An import adds the files, then writes their tags and descriptions. For folders set to **Use only mine**, it also removes the tags and description Copilot generated for those files (the `AITags` and `AIDescription` fields), the same change a user makes in Brand Kit's Edit details. For folders set to **Update their tags and description**, it also replaces the tags and description of images and icons that were in the kit before and have the name of a file in the folder; the plan shows their values now and the new ones before the user confirms. Pictures are never replaced. **Resume import**, **Continue** and **Try these files again** go on with an import the user confirmed. **Refresh the Brand Kit index** (also run at the end of each import) may upload a small temporary image named "index refresh probe" and delete it again. Brand Kit Importer does not delete or change any other asset, and it does not change official or shared kits.
- **The computer:** only its data folder. The installers also write the app's folder and the shortcuts.

## Settings

Optional environment variables, read when Brand Kit Importer starts:

| Variable | Default | Effect |
|---|---|---|
| `BRANDKIT_TENANT_ID` | (none) | Allow only this tenant ID (a GUID). Sign-ins to any other tenant are refused. Recommended for managed computers. |
| `BRANDKIT_KIT_ID` or `BRANDKIT_KIT_NAME` | (none) | Allow only this Personal kit (by its ID, or by its name, ignoring case). Requests for any other kit are refused. |
| `BRANDKIT_HOME` | the data folder above | Use another data folder. |
| `BRANDKIT_BROWSER` | Edge on Windows, Chrome elsewhere, whichever is installed | `edge` or `chrome`. |
| `BRANDKIT_BROWSER_PATH` | (detected) | Full path of the browser to sign in with, for example Chromium on Linux. |
| `BRANDKIT_MAX_FILE_BYTES` | `52428800` (50 MB, Brand Kit's limit) | Largest file to import, to set a lower limit. Brand Kit's own limits (50 MB; SVG icons 10 MB) always apply. |
| `BRANDKIT_DESCRIPTION_WAIT_SECONDS` | `60` | How long after it was added a file waits for Copilot's own tags and description, before it is finished without them (0 to 600). |
| `HTTPS_PROXY`, `NO_PROXY`, `NODE_USE_ENV_PROXY` | (none) | Proxy server for the Node.js connections (see [Network and proxy](#network-and-proxy)). |
| `NODE_EXTRA_CA_CERTS` | (none) | Extra trusted certificate authorities (a PEM file). |

To set them for everyone who uses a copy of Brand Kit Importer, add them to the Start file before you share the folder:

- Windows, in `Start Brand Kit Importer.cmd`, on a new line after `setlocal`: `set BRANDKIT_TENANT_ID=00000000-0000-0000-0000-000000000000`
- macOS and Linux, in `Start Brand Kit Importer.command` or `start.sh`, on a new line after the first line: `export BRANDKIT_TENANT_ID=00000000-0000-0000-0000-000000000000`

You can also set them as user or computer environment variables, for example with Intune or Group Policy. `doctor` shows the tenant restriction in effect.

## Known limitations

- Brand Kit Importer depends on the Brand Kit web app's private endpoints and sign-in flow. A change on Microsoft's side can stop it until it is updated.
- It imports into Personal kits only.
- The first sign-in needs a desktop session, because it shows a browser window.
- Only one Brand Kit Importer can run per data folder. A second start opens the page of the running one.

## Remove it

Quit Brand Kit Importer, delete its folder and, if the installer was used, its shortcuts (see [The installers](#the-installers)), then delete the data folder. A browser or system library that the installer added stays, because other programs can use it. The files already imported stay in Brand Kit.
