
# Yocto Project – Host Machine Setup (ARM64)

## 1\. System Information

- **Architecture:** ARM64 (aarch64)
- **Package Architecture:** arm64
- **Purpose:** Install host dependencies required for Yocto Project development and builds.

### Verify System Architecture

bash

```bash
uname -m
dpkg --print-architecture
```

Expected output:

text

```text
aarch64
arm64
```

## 2\. Update Package Repositories

bash

```bash
sudo apt-get update
sudo apt-get upgrade -y
```

## 3\. Install Yocto Build Dependencies

Install the required host packages:

bash

```bash
sudo apt-get install -y \
    gawk \
    wget \
    git \
    diffstat \
    unzip \
    texinfo \
    gcc \
    build-essential \
    chrpath \
    socat \
    cpio \
    python3 \
    python3-pip \
    python3-pexpect \
    python3-git \
    python3-jinja2 \
    python3-subunit \
    xz-utils \
    debianutils \
    iputils-ping \
    file \
    locales \
    xterm
```

## 4\. Configure System Locale

Generate the English UTF-8 locale:

bash

```bash
sudo locale-gen en_US.UTF-8
```

Verify the locale:

bash

```bash
locale --all-locales | grep en_US
```

## 5\. Verify GCC Installation

bash

```bash
gcc --version
g++ --version
make --version
```

## 6\. Verify Python Installation

bash

```bash
python3 --version
python3 -m pip --version
```

## 7\. Verify Git Installation

bash

```bash
git --version
```

## 8\. Verify Installed Architecture

bash

```bash
dpkg --print-architecture
```

Expected output:

text

```text
arm64
```

## 9\. Packages Excluded from the Original Installation

The following packages were excluded from the original x86-oriented installation command:

| Package | Reason |
| --- | --- |
| `gcc-multilib` | Not required for a standard ARM64 Yocto build. |
| `libsdl1.2-dev` | Not included in the general dependency list; install if required by the selected Yocto release. |
| `git-core` | Replaced by `git`, which is the current package name. |

**Note:** There is no need to uninstall previously installed packages.

## 10\. Final Verification

Run the following commands to verify the development environment:

bash

```bash
uname -m
dpkg --print-architecture
gcc --version
python3 --version
git --version
make --version
```

Expected architecture:

text

```text
aarch64
arm64
```

## 11\. Official Yocto Documentation

- [Yocto Project Quick Build Guide](<https://docs.yoctoproject.org/dev/brief-yoctoprojectqs/index.html>)
- [Yocto Project Documentation](<https://docs.yoctoproject.org/>)

---

## Installation Summary

The ARM64 host machine has been prepared with the standard Yocto Project build dependencies.

- ARM64 architecture verified.
- APT repositories updated.
- Required build tools installed.
- GCC and G++ installed.
- Python 3 development dependencies installed.
- Git installed.
- UTF-8 locale configured.
- `gcc-multilib` excluded because it is not required for a standard ARM64 build.

**Status:** Host dependency installation completed.