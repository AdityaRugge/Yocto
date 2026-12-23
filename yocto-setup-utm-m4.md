# Yocto Setup Guide: MacBook M4 + UTM + Ubuntu 26.04 (ARM64)

*Research compiled 17 Nov 2026. Items I could not verify are listed in the last section.*

---

## 1. TL;DR

- **Do not use Zeus.** It is long end-of-life and does not build well on modern hosts.
- **Use Yocto 6.0 "Wrynose"** (current LTS, supported to April 2030). It officially supports Ubuntu 26.04.
- Run an **ARM64 Ubuntu 26.04 guest in UTM** (not amd64, which would force slow emulation).
- Course concepts carry over, but the **clone/setup commands and some syntax have changed** (see sections 6 and 7).

---

## 2. Which Yocto release?

| Release | Released | Support status | Notes |
|---|---|---|---|
| 6.1 "Blacksail" | 20 Oct 2026 | Until 30 Apr 2027 | Short-lived stable release |
| **6.0 "Wrynose" (LTS)** | 13 May 2026 | **Until 30 Apr 2030** | **Recommended** |
| 5.3 "Whinlatter" | 15 Dec 2025 | Ended 15 Jun 2026 | |
| 5.0 "Scarthgap" (LTS) | 29 Apr 2024 | Until 30 Apr 2028 | Fallback LTS |
| 4.0 "Kirkstone" (LTS) | 25 Apr 2022 | Ended 27 Apr 2026 | |
| 3.0 "Zeus" | 22 Oct 2019 | **Ended 1 Aug 2020** | Your course version |

Wrynose highlights: Linux kernel 6.18 LTS, GCC 15.2, glibc 2.43, and added support for building on Fedora 43, openSUSE Leap 16.0 and **Ubuntu 26.04**.

### Why not Zeus

- Support ended in August 2020; per the Yocto wiki, EOL means no more commits to the repos, only some community help on mailing lists.
- An NXP community report of building a Zeus-based BSP on Ubuntu 24.04 describes Python version mismatches, a gcc that is too new, and many other issues. Ubuntu 26.04 is newer still. *(That Zeus fails on 26.04 is my inference; I found no direct report.)*

---

## 3. Host support: Ubuntu 26.04 and ARM64

- Wrynose's supported distro list includes Ubuntu 22.04, 24.04, 25.04, 25.10 and **26.04 (LTS)**, plus Debian 11/12/13, Fedora 42/43, openSUSE Leap 15.6/16.0, AlmaLinux/Rocky 8/9 and CentOS Stream 9.
- The docs list distro versions but do **not** state CPU architecture.
- Practical evidence for ARM64 hosts: a 2026 write-up built Yocto on Apple Silicon and its build log shows `BUILD_SYS = "aarch64-linux"`, so native ARM64 builds work.
- Keep the build directory on the **VM's own disk**, not on a macOS shared folder; that write-up reports the build fails on the macOS filesystem.
- An older article hit a 16k vs 4k page-size problem inside Docker on Apple Silicon and fixed it by using a full VM. A UTM VM runs its own guest kernel, so it should avoid this *(my inference from their fix, not a UTM-specific test)*.

---

## 4. Create the UTM VM

1. Install UTM.
2. Download the **ARM64 desktop ISO** for Ubuntu 26.04.1 from `cdimage.ubuntu.com` (about 3.9 GB). The ARM64 images live there, not on `releases.ubuntu.com`.
   - `https://cdimage.ubuntu.com/ubuntu/releases/resolute/release/`
3. In UTM: **Create a New Virtual Machine → Virtualize → Linux**, then select the ISO.
   - Guides exist for both *Apple Virtualization* and *QEMU* backends. I found no Yocto-specific comparison, so I can't say which is better.
4. Install Ubuntu with the default options (Erase disk and install Ubuntu).

### Suggested VM sizing

| Resource | Official docs | Apple Silicon write-up | My suggestion |
|---|---|---|---|
| Disk | At least 140 GB free for `core-image-sato` | n/a | 150–200 GB |
| RAM | 32 GB recommended (possible with less, slower) | At least 12 GB (llvm/clang need a lot) | As much as your Mac can spare |
| CPU | Many cores recommended | At least 4 cores | As many as you can spare |

*I don't know your Mac's RAM and free disk. With those numbers I can tune this.*

---

## 5. Install host packages (inside the VM)

Official list for Wrynose on Ubuntu/Debian, plus `python3-websockets`:

```bash
sudo apt-get install build-essential chrpath cpio debianutils diffstat file gawk gcc git \
  iputils-ping libacl1 libcrypt-dev locales python3 python3-git python3-jinja2 \
  python3-pexpect python3-pip python3-subunit socat texinfo unzip wget xz-utils zstd \
  python3-websockets
```

Check the locale (must print a result):

```bash
locale --all-locales | grep en_US.utf8
```

If nothing prints:

```bash
sudo dpkg-reconfigure locales     # enable en_US.UTF-8
```

Notes:
- `python3-websockets` is needed on every Ubuntu/Debian release except Debian 11 and Ubuntu 22.04 (used for fetching prebuilt shared-state artifacts).
- If `oss4-dev` is installed you may see QEMU build failures; fix with `sudo apt build-dep qemu` or `sudo apt remove oss4-dev`.
- Minimum tool versions: Git 1.8.3.1, tar 1.28, Python 3.9, GNU make 4.0, gcc 10.1.

---

## 6. Get Yocto 6.0 (Wrynose)

### Option A: Manual setup (closest to the course)

From the official page *"Setting Up the Poky Reference Distro Manually"*:

```bash
mkdir -p ~/bitbake-builds && cd ~/bitbake-builds
mkdir layers
git clone -b yocto-6.0 https://git.openembedded.org/bitbake ./layers/bitbake
git clone -b yocto-6.0 https://git.openembedded.org/openembedded-core ./layers/openembedded-core
git clone -b yocto-6.0 https://git.yoctoproject.org/meta-yocto ./layers/meta-yocto
source ./layers/openembedded-core/oe-init-build-env
```

This creates a `build/` directory and drops you into it. `conf/local.conf` defaults to `qemux86-64` and the RPM package manager.

### Option B: `bitbake-setup` (the new default in the docs)

```bash
git clone https://git.openembedded.org/bitbake
./bitbake/bin/bitbake-setup init
```

Pick the **poky-wrynose** configuration, then a machine (e.g. `machine/qemuarm64`) and a distro (`distro/poky`). Afterwards:

```bash
source <setup-dir>/build/init-build-env
bitbake-config-build list-fragments
```

With `bitbake-setup`, `local.conf` is largely empty; `MACHINE` and `DISTRO` come from configuration fragments managed with `bitbake-config-build`. To get root login with an empty password during development:

```bash
bitbake-config-build enable-fragment core/yocto/root-login-with-empty-password
```

### Optional: speed up builds with shared-state mirrors

Manual setup: uncomment these lines in `conf/local.conf`:

```
BB_HASHSERVE_UPSTREAM = "wss://hashserv.yoctoproject.org/ws"
SSTATE_MIRRORS ?= "file://.* http://sstate.yoctoproject.org/all/PATH;downloadfilename=PATH"
BB_HASHSERVE = "auto"
BB_SIGNATURE_HANDLER = "OEEquivHash"
```

`bitbake-setup`: `bitbake-config-build enable-fragment core/yocto/sstate-mirror-cdn`.

---

## 7. Is this the same as the course?

**The course (Zeus era):**

```bash
git clone git://git.yoctoproject.org/poky
cd poky
git checkout zeus
source oe-init-build-env
bitbake <image>
```

**Differences on Wrynose:**

1. **No single poky repo.** You clone `bitbake`, `openembedded-core` and `meta-yocto` separately into `layers/`, all on the `yocto-6.0` branch.
2. **Different init script path:** `layers/openembedded-core/oe-init-build-env` instead of `poky/oe-init-build-env`.
3. The rest of the flow is the same: source the script, edit `conf/local.conf`, `bitbake <image>`, `runqemu`.

### What I found about the poky repository (evidence is mixed)

- The mirror's README states the poky repo's **master branch is no longer updated** and points to individual clones or `bitbake-setup`. The `poky` *distro* still exists, now in `meta-yocto`.
- A third-party GitHub issue says the poky "combo" repo is deprecated as of Wrynose, frozen at walnascar, with no wrynose branch.
- The Toaster docs mention a poky `wrynose` branch, which may be stale text.

Check it yourself in the VM:

```bash
git ls-remote --heads https://git.yoctoproject.org/poky | grep -i wrynose
```

- If a branch is printed, `git clone -b wrynose https://git.yoctoproject.org/poky` should match the course more closely.
- If nothing is printed, use the three-repo method (Option A). Either way, the official docs steer you to Option A or B.

---

## 8. First build on an ARM64 host

Official examples use `qemux86-64` and `core-image-sato`. My suggestions for an ARM host:

- In `conf/local.conf` (manual setup) set:
  ```
  MACHINE ?= "qemuarm64"
  ```
- Build a smaller, faster image first:
  ```bash
  bitbake core-image-minimal
  runqemu qemuarm64
  ```
- Reason: running an x86 image on an ARM Mac needs CPU emulation, which is slower *(my inference; not tested)*.
- Exit QEMU with `Ctrl-C` in its terminal window (or the shutdown icon if a GUI appears).

---

## 9. Translating course material to Wrynose

Concepts carry over: layers, recipes, tasks, images, machines. Things that change:

| Topic | Zeus-era course | Wrynose |
|---|---|---|
| Override syntax | `SRC_URI_append`, `FILES_${PN}`, `SRC_URI_append_qemux86` | `SRC_URI:append`, `FILES:${PN}`, `SRC_URI:append:qemux86` (colon replaces underscore since 3.4 "honister") |
| Repo setup | `git clone poky` + `git checkout zeus` | Separate layer clones or `bitbake-setup` |
| `local.conf` | Main configuration file | Still usable with manual setup; largely empty with `bitbake-setup` (fragments instead) |
| Host tooling | Python 3.5-era, older gcc | Python 3.9+, gcc 10.1+ |
| Kernel/toolchain versions | Kernel 5.x era | Kernel 6.18 LTS, GCC 15.2, glibc 2.43 |

Old-style underscore overrides will fail on Wrynose, so this is the main thing to translate as you follow the videos. OE-Core ships a conversion helper, `scripts/contrib/convert-overrides.py`, for migrating whole layers (read its notes; it is not fully automatic).

Useful commands to learn alongside the course:

```bash
bitbake-layers create-layer ../layers/meta-mylayer
bitbake-layers add-layer ../layers/meta-mylayer
```

---

## 10. What I could not verify

- The course syllabus (I did not view it), so I don't know which boards it targets (Raspberry Pi, BeagleBone, etc.).
- Whether Zeus builds on an ARM64 host at all. I found nothing either way.
- Whether KVM acceleration for `runqemu` works inside UTM on an M4 Mac.
- Whether a `wrynose` branch exists in the poky repo (sources conflict; use the `git ls-remote` check above).
- Which UTM backend (Apple Virtualization vs QEMU) is better for Yocto builds.
- Your Mac's RAM and free disk, which determine realistic VM sizing.

**Fallback if you must follow Zeus exactly:** the only route I'd consider is a separate, old Ubuntu ARM64 VM. I did not research whether that works on ARM64, and I would still advise against it because Zeus gets no fixes.

---

## 11. Sources

- Yocto releases and LTS policy: https://docs.yoctoproject.org/ref-manual/release-process.html
- Release table: https://endoflife.date/yocto
- Wrynose announcement: https://www.yoctoproject.org/blog/2026/05/13/yocto-project-6-0-wrynose-is-here/
- Yocto wiki releases (Zeus EOL): https://wiki.yoctoproject.org/wiki/Releases
- 6.0 System Requirements: https://docs.yoctoproject.org/6.0/ref-manual/system-requirements.html
- 6.0 Quick Build: https://docs.yoctoproject.org/6.0/brief-yoctoprojectqs/index.html
- Latest (6.1-tip) Quick Build: https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html
- Manual Poky setup (6.0): https://docs.yoctoproject.org/6.0/dev-manual/poky-manual-setup.html
- Migration notes for 3.4 (override syntax): https://docs.yoctoproject.org/migration-guides/migration-3.4.html
- Poky repo notice: https://github.com/yoctoproject/poky
- Wrynose/poky deprecation issue (third party): https://github.com/aws4embeddedlinux/meta-aws-demos/issues/468
- Zeus on Ubuntu 24.04 (NXP community): https://community.nxp.com/t5/i-MX-Processors/Build-yocto-SDK-BSP-for-imx-linux-zeus-5-4-47-on-ubuntu-24-04/m-p/2042584
- Yocto on Apple Silicon (page size issue): https://ejaaskel.dev/how-to-build-yocto-with-apple-silicon/
- Building Yocto on Apple Silicon (RAM, build dir, aarch64 log): https://xtremekforever.substack.com/p/building-swift-for-yocto-on-macos
- Ubuntu 26.04.1 ARM64 images: https://cdimage.ubuntu.com/ubuntu/releases/resolute/release/
- UTM + Ubuntu 26.04 guides: https://xanzhu.com/blog/install-ubuntu-utm-apple-silicon and https://github.com/jafingerhut/jafingerhut.github.com/blob/master/notes/macos-utm-notes.md
