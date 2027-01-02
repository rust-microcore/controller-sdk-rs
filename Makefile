# Checks in one place — scripts/checks.sh. `make check` = full run (like CI).
# Git hooks install themselves on any make target (idempotent).
# Requires the right version of cargo-deny: cargo install --locked cargo-deny@0.22.3

.PHONY: check check-fast hooks
hooks:
	@bash scripts/install-hooks.sh

check: hooks
	bash scripts/checks.sh

check-fast: hooks
	bash scripts/checks.sh --fast
