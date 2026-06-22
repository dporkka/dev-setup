# Polyglot project task runner for JS/TS, Go, Python, Rust
# Place at the root of your project: ~/projects/myproject/Justfile

set shell := ["bash", "-cu"]
export PATH := "./node_modules/.bin:" + env_var_or_default("PATH", "/usr/local/bin:/usr/bin")

# Default: show available tasks
_default:
    @just --list

# Launch the full tmuxp development session
dev:
    tmuxp load .tmuxp.yaml || tmuxp load ~/.config/tmuxp/project.yaml

# Format all code
fmt:
    just fmt-ts
    just fmt-go
    just fmt-py
    just fmt-rs

fmt-ts:
    #!/usr/bin/env bash
    if [ -f package.json ]; then
        if [ -f biome.json ] || [ -f biome.jsonc ]; then
            npx biome format --write .
        else
            npx prettier --write .
        fi
    fi

fmt-go:
    #!/usr/bin/env bash
    if [ -f go.mod ]; then
        gofumpt -w .
        goimports -w .
    fi

fmt-py:
    #!/usr/bin/env bash
    if [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ]; then
        ruff format .
        ruff check --fix .
    fi

fmt-rs:
    #!/usr/bin/env bash
    if [ -f Cargo.toml ]; then
        cargo fmt
    fi

# Lint all code
lint:
    just lint-ts
    just lint-go
    just lint-py
    just lint-rs

lint-ts:
    #!/usr/bin/env bash
    if [ -f package.json ]; then
        if [ -f biome.json ] || [ -f biome.jsonc ]; then
            npx biome lint .
        else
            npx eslint .
        fi
    fi

lint-go:
    #!/usr/bin/env bash
    if [ -f go.mod ]; then
        go vet ./...
        if command -v golangci-lint >/dev/null 2>&1; then
            golangci-lint run
        fi
    fi

lint-py:
    #!/usr/bin/env bash
    if [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ]; then
        ruff check .
    fi

lint-rs:
    #!/usr/bin/env bash
    if [ -f Cargo.toml ]; then
        cargo clippy --all-targets --all-features -- -D warnings
    fi

# Type check
 typecheck:
    just typecheck-ts
    just typecheck-py
    just typecheck-rs

typecheck-ts:
    #!/usr/bin/env bash
    if [ -f tsconfig.json ]; then
        npx tsc --noEmit
    fi

typecheck-py:
    #!/usr/bin/env bash
    if [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ]; then
        pyright
    fi

typecheck-rs:
    #!/usr/bin/env bash
    if [ -f Cargo.toml ]; then
        cargo check
    fi

# Run tests
test:
    just test-ts
    just test-go
    just test-py
    just test-rs

test-ts:
    #!/usr/bin/env bash
    if [ -f package.json ]; then
        if npm run | grep -q "test"; then
            npm test
        fi
    fi

test-go:
    #!/usr/bin/env bash
    if [ -f go.mod ]; then
        go test ./...
    fi

test-py:
    #!/usr/bin/env bash
    if [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ]; then
        pytest
    fi

test-rs:
    #!/usr/bin/env bash
    if [ -f Cargo.toml ]; then
        cargo test
    fi

# Watch tests
test-watch:
    #!/usr/bin/env bash
    if [ -f package.json ] && npm run | grep -q "test:watch"; then
        npm run test:watch
    elif [ -f Cargo.toml ]; then
        cargo watch -x test
    elif [ -f go.mod ] && command -v gotestsum >/dev/null 2>&1; then
        gotestsum --watch ./...
    else
        echo "No test watcher configured"
        exec bash
    fi

# Build
build:
    just build-go
    just build-rs

build-go:
    #!/usr/bin/env bash
    if [ -f go.mod ]; then
        go build ./...
    fi

build-rs:
    #!/usr/bin/env bash
    if [ -f Cargo.toml ]; then
        cargo build
    fi

# Run development server/logs
logs:
    #!/usr/bin/env bash
    if [ -f package.json ] && npm run | grep -q "dev"; then
        npm run dev
    elif [ -f docker-compose.yml ]; then
        docker compose logs -f
    else
        echo "No logs command configured"
        exec bash
    fi

# AI agent helpers
agent:
    claude-code

agent-aider:
    aider

# Run full CI-quality check locally
ci: fmt lint typecheck test build

# Clean build artifacts
clean:
    #!/usr/bin/env bash
    rm -rf node_modules dist .next target .pytest_cache __pycache__ .ruff_cache
    find . -type d -name __pycache__ -exec rm -rf {} +
    find . -type f -name '*.pyc' -delete
