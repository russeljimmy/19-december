# BrowserOS Linux Remote Desktop

Run the **original BrowserOS** Linux AppImage in a lightweight virtual desktop
and access it through a browser using noVNC. This project replaces the former
Chromium-in-Docker setup; it does not install BrowserOS Neo and does not change
the host Linux release.

## Requirements

- Ubuntu 24.04 (amd64) or a compatible x86_64 Linux distribution
- An X11 virtual display, VNC server, and noVNC proxy (installed below)
- Internet access to download the official BrowserOS AppImage
- About 300 MB for the AppImage, plus browser profile/cache space

The tested environment has 2 CPU cores and 8 GB RAM. BrowserOS itself uses
more resources when pages, tabs, or extensions are active; keep the number of
open tabs modest for the smoothest experience.

## Install

Install the system packages on Ubuntu 24.04:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl libfuse2t64 novnc openbox websockify x11vnc xvfb
```

Then download the official **original** BrowserOS AppImage:

```bash
./install.sh
```

The AppImage is stored in `~/Applications/BrowserOS.AppImage`, outside the
repository. The installer downloads from the original BrowserOS link published
on [browseros.com/download](https://www.browseros.com/download/), checks the
download is an ELF executable, and makes it executable. It does not download
BrowserOS Neo. The AppImage is not committed to Git.
The project scripts and documentation use the repository license; the
separately downloaded BrowserOS application remains subject to its upstream
license and terms.

## Start and connect

```bash
./start.sh
```

On first start, choose a VNC password when prompted. VNC's password format
supports at most 8 characters. To reuse a password without an interactive
prompt in new Codespaces, add a repository Codespaces secret under **Settings
→ Codespaces → Codespaces secrets** in your GitHub account settings, named
`BROWSEROS_VNC_PASSWORD`, and grant it access to this repository. It must
contain 6–8 printable ASCII characters. The secret is applied each time the
desktop starts, and the password file is stored with owner-only permissions
outside the repository. Restart an existing Codespace after adding the secret.
Do not put the password in the repository.

Open the **noVNC web page**:

```text
http://localhost:6080/vnc.html?autoconnect=true&resize=scale
```

Port `6080` is the browser-based desktop. Port `5900` is the raw VNC protocol
for VNC client applications, not a web page. In GitHub Codespaces, forward
port 6080 as **private** and open its forwarded HTTPS URL ending in
`/vnc.html?autoconnect=true&resize=scale`. Be signed in to GitHub to use the
private forwarded URL. Do not expose the VNC or BrowserOS control ports publicly.

## Management

```bash
./status.sh  # Check BrowserOS and noVNC
./stop.sh    # Stop this project's desktop processes
```

BrowserOS profile data remains in its normal user profile under
`~/.config/browser-os/.browseros`; it is not stored in the repository. noVNC listens on
`127.0.0.1:6080` by default. Set `NOVNC_BIND_ADDRESS=0.0.0.0` only when your
remote desktop host requires a non-loopback listener, and restrict access with
the host firewall / private port forwarding.

The display defaults to `1280x720x24` to limit rendering and framebuffer work.
Override it with `BROWSEROS_DISPLAY` (for example `:99`),
`DISPLAY_WIDTH`, `DISPLAY_HEIGHT`, and `DISPLAY_DEPTH`. BrowserOS starts with
GPU acceleration disabled for virtual-display compatibility; it otherwise
uses the normal browser sandbox.

## Troubleshooting

- **AppImage cannot start:** confirm `libfuse2t64` is installed and that the
  AppImage is executable (`chmod +x ~/Applications/BrowserOS.AppImage`).
- **Port already in use:** stop the old service or select another noVNC port
  with `NOVNC_PORT`. The raw VNC port is configurable with `VNC_PORT`.
- **Blank/slow desktop:** check `~/.cache/browseros-vnc/` logs; try a smaller
  display and close unused tabs/extensions.
- **Codespaces shows an error:** open the forwarded **6080** port rather than
  5900, and ensure the port visibility is private.

Logs and PID files are stored under `~/.cache/browseros-vnc/`.