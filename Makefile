SHELL := bash

VERIFY_WORKERS ?= $(shell nproc 2>/dev/null | awk '{w=int($$1/2); if (w<1) w=1; print w}')
ifeq ($(strip $(VERIFY_WORKERS)),)
VERIFY_WORKERS := 4
endif

.PHONY: help verify-push verify-full verify

help:
	@printf '%s\n' \
	  'make verify-push  Fast push gate (typecheck, lint, unit tests; no Electron build or runtime smoke)' \
	  'make verify-full  Full verification (verify-push, one Electron package build, packaged runtime smoke test)' \
	  'make verify       Alias of verify-full'

verify-push:
	pnpm typecheck
	pnpm lint
	node --test --test-concurrency=$(VERIFY_WORKERS) test/extract-posts.cjs test/main-process.cjs

verify-full: verify-push
	pnpm package
	@bash -c 'set -euo pipefail; 	if [ "$$(uname -s)" = "Linux" ] && [ -z "$${DISPLAY:-}" ] && command -v xvfb-run >/dev/null 2>&1; then 	  xvfb-run -a node test/runtime-smoke.cjs; 	else 	  node test/runtime-smoke.cjs; 	fi'

verify: verify-full
