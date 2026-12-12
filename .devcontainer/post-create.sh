#!/bin/sh
# Runs once in the dev container after it is created (postCreateCommand in devcontainer.json).
cd "$(git rev-parse --show-toplevel)" || exit 1

# The image ships a released VCST; replace it with this checkout, installed in editable mode.
pip install -e . || echo "post-create: could not install this checkout, the image's VCST is still in use" >&2

# The pre-commit hook (.githooks/pre-commit) needs ruff and mdformat, in the versions the Lint workflow pins.
version() { sed -n "s/.*$1: \"\(.*\)\".*/\1/p" .github/workflows/lint.yml; }
if pip install "ruff==$(version RUFF_VERSION)" "mdformat==$(version MDFORMAT_VERSION)" \
        "mdformat-gfm==$(version MDFORMAT_GFM_VERSION)"; then
    # Written to .git/config, which the host shares: commits made on the host run the hook as well.
    git config core.hooksPath .githooks
else
    echo "post-create: could not install ruff and mdformat, the pre-commit hook is not enabled" >&2
fi

fpga-env-check || true
