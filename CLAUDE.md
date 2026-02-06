# CLAUDE.md

This file provides guidance to Claude Code when working with the vLLM codebase.

## Project Overview

vLLM is a high-throughput, memory-efficient inference and serving engine for large language models (LLMs). It provides an OpenAI-compatible API server, a Python LLM class for offline inference, and gRPC serving capabilities.

## Build & Install

vLLM requires Python 3.10-3.13 and PyTorch 2.9.1. Building from source requires CUDA/ROCm toolkits, cmake, and ninja.

```bash
pip install -e .  # Editable install (requires torch and CUDA)
```

Note: The project cannot be installed in environments without torch/CUDA. The C/CUDA extensions are compiled during installation.

## Linting

The project uses pre-commit hooks with multiple linters. The primary linting tool is **ruff**.

```bash
# Run ruff linter on specific files
ruff check <file>
ruff check --fix <file>

# Run ruff formatter
ruff format <file>

# Run all pre-commit hooks on specific files
pre-commit run --files <file1> <file2> ...

# Run a specific pre-commit hook
pre-commit run ruff-check --files <file>
pre-commit run ruff-format --files <file>
pre-commit run typos --files <file>
```

### Linting rules (configured in pyproject.toml)

- **ruff-check**: pycodestyle (E), pyflakes (F), pyupgrade (UP), flake8-bugbear (B), flake8-implicit-str-concat (ISC), flake8-simplify (SIM), isort (I), flake8-logging-format (G)
- **ruff-format**: Code formatting with docstring-code-format enabled
- **typos**: Spell checking
- **clang-format**: C++/CUDA formatting (for csrc/)
- **mypy**: Type checking with pydantic plugin (runs in CI per Python version)

### Pre-commit hooks also enforce

- SPDX license headers on Python files
- No direct `import triton` (use `vllm.triton_utils`)
- No direct `import pickle`/`import cloudpickle` in new code
- No `import re` — use `import regex as re` instead
- Signed-off-by in commit messages (DCO)
- Root `__init__.py` lazy import validation

## Testing

Tests use **pytest** and are located in `tests/`. Most tests require torch and GPU hardware.

```bash
# Run a specific test file
pytest -v -s tests/test_config.py

# Run tests with a marker
pytest -v -s -m 'cpu_test' tests/

# Run a specific test directory
pytest -v -s tests/config/
```

### Test markers (from pyproject.toml)

- `cpu_test` — CPU-only tests, no GPU required
- `cpu_model` — Model tests for CPU
- `core_model` — Model tests run on every PR
- `distributed` — Distributed GPU tests only
- `slow_test` — Long-running tests
- `skip_v1` — Skip under v1 engine
- `optional` — Skipped by default, use `--optional` to include

### Quick CPU-only tests

```bash
pytest -v -s tests/test_outputs.py
pytest -v -s tests/test_inputs.py
pytest -v -s tests/test_logger.py
pytest -v -s tests/test_config.py
pytest -v -s tests/test_envs.py
```

Note: Even "simple" tests require torch at import time (via conftest.py and vllm itself). Tests cannot run in environments without torch installed.

## Project Structure

```
vllm/                    # Main source code
├── config/              # Model and engine configuration
├── engine/              # LLM and async engines
├── entrypoints/         # User-facing APIs (LLM class, API server, CLI, OpenAI compat)
│   ├── cli/             # Command-line interface
│   ├── openai/          # OpenAI-compatible API
│   └── serve/           # Production serving
├── model_executor/      # Model loading and execution
├── distributed/         # Distributed inference (tensor/pipeline/data parallelism)
├── v1/                  # Next-generation inference engine
├── multimodal/          # Multi-modal model support
├── lora/                # LoRA adapter support
├── inputs/              # Prompt type definitions
├── transformers_utils/  # HuggingFace integration
└── triton_utils/        # Triton kernel utilities

csrc/                    # C++/CUDA kernels
tests/                   # Test suite
requirements/            # Dependency specifications
```

### Key entry points

- `vllm/entrypoints/llm.py` — Main `LLM` class for offline inference
- `vllm/entrypoints/api_server.py` — OpenAI-compatible REST API server
- `vllm/entrypoints/cli/main.py` — CLI entry point (`vllm` command)
- `vllm/config/` — All configuration classes
- `vllm/engine/` — Core engine logic

## Code Conventions

- Use `import regex as re` instead of `import re` (enforced by pre-commit)
- Use `from vllm.triton_utils import triton` instead of `import triton` directly
- Avoid direct `pickle`/`cloudpickle` imports
- All Python files should have SPDX license headers
- Commits must include `Signed-off-by:` line (DCO requirement)
