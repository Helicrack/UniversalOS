# UniversalOS

**UniversalOS** is a small, Debian-based Linux distribution project designed to build a bootable
`amd64` live ISO for testing in VirtualBox. The first edition uses XFCE, a Spanish-first setup,
NetworkManager, Firefox ESR, and a custom UniversalOS welcome utility.

> This is the complete project source/configuration. The ISO is produced on your computer by
> running `./build.sh`; the build downloads Debian packages and therefore needs an internet
> connection.

## Build requirements

- A 64-bit Debian 13 (Trixie) or Ubuntu 24.04/24.10/25.04/25.10 build machine.
- Internet connection and at least 25 GB free disk space.
- 4 GB RAM minimum (8 GB recommended).
- Run the build from a Linux terminal. Building directly on Windows is not supported; use a
  Debian/Ubuntu VM or WSL2 with a systemd-enabled Debian/Ubuntu environment.

## Build

From this directory:

```bash
chmod +x build.sh
./build.sh
```

The script installs the required host packages using `sudo`, configures Debian Live Build,
and creates:

```text
output/live-image-amd64.hybrid.iso
```

If your host is not Debian/Ubuntu, install the equivalent tools manually:
`live-build debootstrap squashfs-tools xorriso dosfstools mtools`, then run `./build.sh`.

## Test in VirtualBox

1. Create a new VM named **UniversalOS**.
2. Type: Linux; Version: Debian (64-bit).
3. Assign 2 CPU cores and 4 GB RAM (2 GB may work).
4. Create a 25 GB virtual disk if you want to install it later. The current image is a live system;
   it does not automatically install itself to that disk.
5. In Settings → Storage, mount `output/live-image-amd64.hybrid.iso` in the optical drive.
6. Start the VM and choose the default live boot option.

For a smoother desktop, enable 3D acceleration only if it works reliably on your host.

## What is included

- Debian 13 Trixie base, `amd64`.
- XFCE desktop environment and LightDM login manager.
- NetworkManager, Firefox ESR, terminal, file manager, text editor and system utilities.
- UniversalOS branding (`/etc/os-release`, login issue, wallpaper and welcome app).
- Spanish locale defaults and Latin American keyboard layout.
- Live user: `universal`. The live session may ask for a password only if a particular desktop
  action requires one; administrative tasks use `sudo`.

## Project structure

```text
UniversalOS/
├── build.sh
├── clean.sh
├── README.md
└── config/
    ├── package-lists/
    │   └── universalos.list.chroot
    ├── includes.chroot/
    │   ├── etc/skel/
    │   ├── usr/local/bin/
    │   └── usr/share/
    └── hooks/normal/
        └── 0100-universalos.hook.chroot
```

## Important notes

- This is a first bootable desktop edition, not a new Linux kernel. It is a customized Debian Live
  system with its own name, branding, package selection and defaults.
- The build script pins Debian **Trixie**. Debian repositories and package availability can change.
- Do not run the build as root; the script invokes `sudo` only for installing host dependencies.
- The build can take a while because it downloads and assembles the full live filesystem.
- To keep the first build reproducible, avoid changing the distribution codename unless you also
  review package availability and live-build compatibility.


## Build automatically with GitHub Actions

The project includes `.github/workflows/build-iso.yml`.

1. Create a GitHub repository and upload the contents of this project.
2. Open the repository's **Actions** tab.
3. Select **Build UniversalOS ISO**.
4. Press **Run workflow** (or push a commit to the `main` branch).
5. When the run finishes, open the run and download the artifact named
   `UniversalOS-1.0-amd64-ISO`.

The artifact is a downloadable ISO, not an installer application. Uploads are retained for
7 days by this workflow. GitHub-hosted runner disk space and execution limits can affect large
Linux image builds; if the build fails due to disk space, use a larger runner or a self-hosted
Linux runner with at least 25 GB free.
