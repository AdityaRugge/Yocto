# Understanding Yocto: Concepts, Your Project Layout, and Building for BeagleBone Black

*Written for a beginner. Based on your real setup (Yocto 6.0 "Wrynose", Ubuntu 26.04 ARM64 in UTM, project in `~/yocto/bitbake-builds`). Where something comes from my general Yocto knowledge and not from a source I checked during our conversation, I mark it **(general knowledge)**.*

---

## 1. What is Yocto and what is it for?

Normal Linux distributions (Ubuntu, Fedora) are built for PCs and servers. An embedded device (a router, a camera, a BeagleBone board) has little storage and memory and runs one specific job. It needs a **small, custom Linux built just for that hardware**.

The **Yocto Project** is a toolkit for building that custom Linux. You tell it:

- which hardware you target (the **machine**, e.g. `beaglebone-yocto`),
- which software you want inside (the **image**, e.g. `core-image-minimal`),
- which general rules to follow (the **distro**, e.g. `poky`),

and it downloads the source code, compiles everything from scratch, and produces a bootable image for your board. Nothing is copied from a PC distribution; it is all built from source for your device.

**Why use it instead of installing a ready-made image?**

- You control exactly what is in the system (smaller, faster, more secure).
- Builds are repeatable: the same inputs give the same result.
- You can support many different boards from the same configuration.
- Releases are maintained for years. Your release, Wrynose, is a Long Term Support (LTS) release supported until April 2030.

---

## 2. The key names, in simple words

**Note on "Bitbucket":** Bitbucket is a website for hosting Git code (like GitHub). It has nothing to do with Yocto. The tool you are using is called **BitBake**.

| Name | What it is | Kitchen analogy |
|---|---|---|
| **Yocto Project** | The umbrella project that maintains all the tools and releases | The restaurant group |
| **BitBake** | The engine that reads recipes and runs the build steps (download, compile, package) | The cook |
| **Recipe (`.bb` file)** | Instructions for building one piece of software | One recipe |
| **OpenEmbedded-Core (the `meta` layer)** | The base collection of recipes and rules everything else builds on | The basic pantry and cookbook |
| **Layer (`meta-...`)** | A folder of related recipes and settings; layers stack on top of each other | A chapter of the cookbook |
| **Poky** | A reference set of default choices (the *distro*), set with `DISTRO = "poky"` | A house style or fixed menu |
| **Machine** | A description of the target hardware (CPU, kernel, bootloader) | Which oven you cook for |
| **Image** | The final result: a complete bootable system, e.g. `core-image-minimal` | The finished dish |

### BitBake vs Poky in one line

BitBake is the **tool that builds**. Poky is a **set of default choices** the build follows. You can run BitBake without Poky; that is what you had earlier when `DISTRO` showed `nodistro`.

### What "Poky" used to mean vs now

- Poky used to also mean one big Git repository bundling BitBake, OpenEmbedded-Core and `meta-yocto`, which is what your Zeus-era course clones.
- For Wrynose, that combined repository is deprecated. The release announcement says the project now has users directly use the `openembedded-core`, `bitbake` and `meta-yocto` repositories. That is why you cloned three repos instead of one.
- The **distro named "poky" still exists**; it lives in `meta-yocto/meta-poky`.

### Why Poky vs nodistro matters

The Wrynose migration notes say the default `nodistro` setup now uses **systemd** as init manager, while Poky stays on **SysVinit**. Your `bitbake-getvar INIT_MANAGER` confirmed `sysvinit` with Poky enabled. A Zeus-era course assumes the Poky behaviour.

---

## 3. Your project's file system and what each part does

This is your layout. Parts marked **(verified)** appeared in your command output or the official docs we read; parts marked **(general knowledge)** are standard Yocto layout I did not check on your machine.

```
~/yocto/bitbake-builds/                 <- your top folder; run commands from here
│
├── layers/                             <- all the "cookbooks" (source code of Yocto itself)
│   ├── bitbake/                        <- the build engine (BitBake)                    (verified)
│   ├── openembedded-core/              <- the base layer collection                      (verified)
│   │   ├── meta/                       <- THE core layer: base recipes, classes, config  (verified)
│   │   │   ├── conf/                   <- core settings                                  (verified)
│   │   │   │   ├── bitbake.conf        <- master defaults (e.g. DISTRO default)          (verified)
│   │   │   │   ├── distro/             <- distro definitions                              (verified)
│   │   │   │   ├── machine/            <- machine definitions, e.g. qemuarm64            (general knowledge)
│   │   │   │   └── templates/default/  <- sample local.conf / bblayers.conf              (verified)
│   │   │   ├── classes/                <- reusable build logic shared by recipes         (general knowledge)
│   │   │   └── recipes-*/              <- the recipes themselves, grouped by topic       (general knowledge)
│   │   ├── scripts/                    <- helper scripts (e.g. install-buildtools)       (verified in docs)
│   │   └── oe-init-build-env           <- the script you "source" to set up your shell   (verified)
│   │
│   └── meta-yocto/                     <- Yocto's integration layers                     (verified)
│       ├── meta-poky/                  <- the "poky" distro settings                     (verified)
│       └── meta-yocto-bsp/             <- reference hardware, incl. BeagleBone           (verified)
│
└── build/                              <- YOUR build directory (created by init script)  (verified)
    ├── conf/
    │   ├── local.conf                  <- your settings: MACHINE, DISTRO, etc.           (verified)
    │   └── bblayers.conf               <- the list of layers this build uses             (verified)
    ├── downloads/                      <- downloaded source code                         (general knowledge)
    ├── sstate-cache/                   <- cache of finished build steps, speeds rebuilds (general knowledge)
    └── tmp/                            <- everything BitBake builds                      (general knowledge)
        ├── work/                       <- per-recipe working folders (big!)              (general knowledge)
        └── deploy/images/<machine>/    <- your FINAL images end up here                  (verified by BeagleBone sources)
```

### What each part means for you

| Part | Role | You edit it? |
|---|---|---|
| `layers/bitbake` | The engine. Reads recipes, schedules and runs tasks. | No |
| `layers/openembedded-core/meta` | Core recipes and rules. The foundation of every build. | No (add your own layer instead) |
| `layers/meta-yocto/meta-poky` | Poky's defaults (distro name, init system, etc.). | No |
| `layers/meta-yocto/meta-yocto-bsp` | Board support for reference hardware like `beaglebone-yocto`. | No |
| `oe-init-build-env` | Prepares your terminal so the `bitbake` command works. Run it in **every new terminal**. | No |
| `build/conf/local.conf` | **Your main settings file.** Change `MACHINE` and `DISTRO` here. | **Yes** |
| `build/conf/bblayers.conf` | Which layers are active. Change it with `bitbake-layers add-layer`. | Via the command |
| `build/tmp/deploy/images/...` | Where finished images appear. | Read only |

**Golden rule:** don't edit files inside `layers/`. Put your changes in `build/conf/` or in your own layer (e.g. `meta-mylayer`), so you can update the official layers cleanly.

### Why the folder move broke your build

`build/conf/bblayers.conf` stores **absolute paths** to the layers. When you moved the folder, the saved paths pointed at the old location. Regenerating `build/` fixed it. The `layers/` folder was never the problem.

---

## 4. How a build works, step by step (general knowledge)

When you run `bitbake core-image-minimal`, roughly this happens:

1. **Parse.** BitBake reads all the recipes in all active layers (listed in `bblayers.conf`).
2. **Plan.** It works out everything the image needs and in what order.
3. **For each piece of software**, it runs a chain of tasks: fetch the source, unpack, patch, configure, compile, install, package.
4. **Cache.** Results are saved in `sstate-cache` so unchanged pieces are not rebuilt next time.
5. **Assemble the image.** All packages are combined into a root filesystem, then packed with the kernel and bootloader into a bootable image (for BeagleBone: a `.wic` SD-card image).
6. **Deliver.** The final files appear in `build/tmp/deploy/images/<machine>/`.

This is why the first build takes hours (it compiles everything, including the compiler toolchain), while later builds are much faster.

### The three settings that define a build

```
MACHINE = which hardware        (e.g. beaglebone-yocto)
DISTRO  = which default policies (e.g. poky)
image   = what goes inside       (e.g. core-image-minimal, passed to bitbake)
```

Everything else is detail on top of these three.

---

## 5. Building for the BeagleBone Black

### Is it supported?

Yes. The Yocto hardware README for `meta-yocto-bsp` lists the Texas Instruments Beaglebone as `beaglebone-yocto`, an ARM Cortex-A8 board, tested on the Beaglebone Black A6. The Wrynose layer index also lists `beaglebone-yocto` in `meta-yocto-bsp`. A 2026 community project documents building for the BeagleBone Black on Wrynose with Poky and the `beaglebone-yocto` machine. You already added `meta-yocto-bsp` to your layers.

### Steps

Run these from `~/yocto/bitbake-builds`, after sourcing the init script (`source ./layers/openembedded-core/oe-init-build-env`).

**1. Set the machine** (edit the existing line, don't add a second one):

```bash
sed -i 's/^MACHINE ??= "qemuarm64"/MACHINE ??= "beaglebone-yocto"/' conf/local.conf
bitbake-getvar MACHINE        # expect MACHINE="beaglebone-yocto"
```

**2. Build a minimal image first** (smaller and faster than `core-image-sato`):

```bash
bitbake core-image-minimal
```

**3. Find the result:**

```bash
ls tmp/deploy/images/beaglebone-yocto/
```

The machine config builds a `.wic` image (a complete SD-card image) plus a `.wic.bmap` file. The exact filename may differ, for example a 2026 project's output ends in `.wic.zst`, so use what `ls` shows.

**4. Flash an SD card.** A 2026 project uses `bmaptool`; the board README uses `dd`. **Check the device name very carefully** with `lsblk` before and after inserting the card. Writing to the wrong device can erase a real disk.

**5. Boot the board.** The board README assumes the Black's eMMC has been erased so it boots from SD. The 2026 project instead says to hold the **S2** button while applying power. I haven't verified which is more reliable on your board; try S2 first.

**6. Serial console.** The machine config sets 115200 baud serial consoles, so you need a USB-to-serial cable to see boot messages.

---

## 6. Open points I could not verify for your setup

- **32-bit target on an ARM64 Apple Silicon host.** BeagleBone Black is 32-bit ARM. An earlier write-up reported problems building arm32 images on Apple Silicon because of a 16k vs 4k page-size conflict when target programs run during the build. It was fixed by using a full VM. Your UTM VM should avoid this in theory, but I did not test it. Quick check in the VM: `getconf PAGESIZE` (hoping for `4096`).
- **Flashing from a Mac host.** I have not researched whether UTM passes an SD-card reader through to the VM, or which macOS tool is best. Ask me when you reach that step.
- **Disk space.** You had about 80 GB free. The docs recommend at least 140 GB for `core-image-sato`, and I found no official figure for `core-image-minimal`. Watch `df -h ~` during the build.
- **Your course's board.** I did not see the course syllabus, so I don't know which board or layers it uses. Check before relying on `beaglebone-yocto`.
- **The `LOCPATH` mystery.** I never found what set `LOCPATH` on your VM. The `unset LOCPATH` workaround in `~/.bashrc` fixes the symptom.

---

## 7. Daily workflow cheat sheet

```bash
# every new terminal:
cd ~/yocto/bitbake-builds
source ./layers/openembedded-core/oe-init-build-env     # puts you in build/

# check your settings:
bitbake-getvar MACHINE
bitbake-getvar DISTRO

# build:
bitbake core-image-minimal

# list active layers / add a layer:
bitbake-layers show-layers
bitbake-layers add-layer ../layers/<path-to-layer>
```

---

## 8. Sources

- Wrynose announcement: https://www.yoctoproject.org/blog/2026/05/13/yocto-project-6-0-wrynose-is-here/
- 6.0 Migration notes (init manager, templates): https://docs.yoctoproject.org/6.0/migration-guides/migration-6.0.html
- 6.0 Manual Poky setup: https://docs.yoctoproject.org/6.0/dev-manual/poky-manual-setup.html
- 6.0 BSP guide (layer example): https://docs.yoctoproject.org/bsp-guide/bsp.html
- Poky repository notice: https://github.com/yoctoproject/poky
- meta-yocto-bsp hardware README (BeagleBone): https://github.com/lgirdk/poky/blob/master/meta-yocto-bsp/README.hardware.md
- `beaglebone-yocto.conf` machine file: https://github.com/yoctoproject/poky/blob/master/meta-yocto-bsp/conf/machine/beaglebone-yocto.conf
- Wrynose layer index (machines): https://layers.openembedded.org/layerindex/branch/master/machines/?q=beaglebone&search=1
- Community BeagleBone Black on Wrynose: https://github.com/shijomts4-dev/yocto_bbb
- Yocto on Apple Silicon (page-size issue): https://ejaaskel.dev/how-to-build-yocto-with-apple-silicon/
