![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/llmfit-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/llmfit-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/llmfit-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/llmfit-debian)

<h1>
   <p align="center">
     <a href="https://github.com/AlexsJones/llmfit"><img src="https://github.com/dariogriffo/llmfit-debian/blob/main/llmfit-logo.svg" alt="llmfit Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/llmfit-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>llmfit for Debian
   </p>
</h1>
<p align="center">
 llmfit: find out which local LLMs your hardware can run, and how well.
</p>

# llmfit for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [llmfit](https://github.com/AlexsJones/llmfit) hosted at [deb.griffo.io](https://deb.griffo.io)

llmfit detects your RAM, CPU and GPUs and scores hundreds of open-weight
language models for fit, estimated speed and quality at each quantization, in
a terminal UI or as CLI commands with JSON and CSV output.

Currently supported distros are:
- Debian: Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu: Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64)
- arm64 (aarch64)
- riscv64

These are the Linux architectures upstream publishes, so there are no i386,
armhf or armel packages.

The amd64 and arm64 packages contain upstream's statically linked `llmfit`
binary (musl build, no runtime dependencies). Upstream has no musl build for
riscv64, so that package uses its glibc build, which needs glibc 2.27 or newer
and runs on every supported suite. Every download is verified against
upstream's `.sha256` file.

GPU detection uses the vendor tools when they are installed: `nvidia-smi`
(from the NVIDIA driver), `rocm-smi`, `lspci` (`pciutils`) and `vulkaninfo`
(`vulkan-tools`). They are Suggests, not Depends. The TUI starts a local web
dashboard on `127.0.0.1:8787`; `--no-dashboard` turns it off. llmfit never
upgrades itself (`llmfit doctor` only reports a newer release): updates come
through apt.

This is an unofficial community project to provide a package that's easy to
install on Debian and Ubuntu. If you're looking for the llmfit source code, see
[llmfit](https://github.com/AlexsJones/llmfit).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-llmfit-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-llmfit-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/llmfit-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y llmfit
```

Then run `llmfit` for the TUI, or `llmfit fit` for a plain table.

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/llmfit-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo dpkg -i <filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <llmfit_version> <build_version> <architecture>
# Example: ./build.sh 1.1.27 1 arm64
```

### Build for all architectures
```sh
./build.sh <llmfit_version> <build_version> all
# Example: ./build.sh 1.1.27 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, riscv64)

## Disclaimer

- This repo is not open for issues related to llmfit. This repo is only for _unofficial_ Debian packaging.
