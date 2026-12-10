# SPORTSSTATS: Install and Run Guide

## Prerequisites
- Python 3.10+ (tested on Python 3.13)
- Multipass and `cloudmesh-ai-vm` (`cmx`) for local VM deployment
- Store any optional API keys outside Git in `~/.config/sportsstats/envrc` (`chmod 600`)

## Quick Start (Makefile)
```bash
make install
make test
make demo
make start
```

## One-Command Deployment & Verification
- `make deploy`: installs the package, runs all 34 unit/API tests, executes the NBA dataset import & evaluation demo, and builds the MkDocs site.
- `make start`: launches the FastAPI service on `http://127.0.0.1:8000` (interactive docs at `/docs`).
- `make precommit`: checks tracked files for accidental secrets or private keys before committing.
- `make doc` / `make view`: builds or previews the MkDocs documentation locally.
