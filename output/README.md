<div align="center">

# llmfit

**Find out which local LLMs your hardware can run, and how well.**

![GitHub Release](https://img.shields.io/github/v/release/AlexsJones/llmfit?display_name=tag)
![GitHub License](https://img.shields.io/github/license/AlexsJones/llmfit)

</div>

## About

llmfit inspects your CPU, system RAM, GPUs, VRAM and accelerators and scores
hundreds of open-weight language models for fit, estimated tokens per second
and quality at each quantization.

Run `llmfit` for the interactive terminal UI, or use the CLI: `llmfit fit`,
`llmfit recommend`, `llmfit plan <model>`, `llmfit info <model>`,
`llmfit system`. Add `--json` or `--csv` for scripts and agents. It can also
download GGUF weights, start llama.cpp, benchmark running Ollama, llama.cpp,
vLLM or LM Studio servers, plan Kubernetes or Ray GPU clusters
(`llmfit cluster`), and serve a REST API (`llmfit serve`) or an MCP server.

## Hardware detection

GPU detection uses the vendor tools when they are on `PATH`: `nvidia-smi`
(installed with the NVIDIA driver), `rocm-smi`, `lspci` (package `pciutils`)
and `vulkaninfo` (package `vulkan-tools`). They are suggested, not required;
`--memory` overrides the detected VRAM.

The TUI starts a local web dashboard on `127.0.0.1:8787` in the background;
`--no-dashboard` turns it off.

There is no self-updater: updates come through apt.

**[Read the documentation](https://github.com/AlexsJones/llmfit#readme)**
