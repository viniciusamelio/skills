#!/usr/bin/env bash
set -euo pipefail

# Prints the facts that decide what idiomatic code means in a repository or
# package: languages by file count, manifests, version pins, tool
# configuration, and contributor instructions. Read-only.
#
# Usage: detect-stack.sh [path]   (defaults to the current directory)

ROOT="${1:-.}"
cd "$ROOT"

# Dependency, build, and generated directories hold code the project did not
# write, so they would skew both the language counts and the manifest list.
PRUNE='-name node_modules -o -name vendor -o -name .git -o -name dist -o -name build -o -name target -o -name .dart_tool -o -name .venv -o -name venv -o -name __pycache__ -o -name Pods -o -name .gradle -o -name .next -o -name .nuxt -o -name coverage -o -name .idea -o -name bin -o -name obj'

list_files() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files --cached --others --exclude-standard -- .
  else
    # shellcheck disable=SC2086
    find . \( $PRUNE \) -prune -o -type f -print | sed 's|^\./||'
  fi
}

find_named() {
  # shellcheck disable=SC2086
  find . -maxdepth 4 \( $PRUNE \) -prune -o -type f \( "$@" \) -print 2>/dev/null | sed 's|^\./||' | sort
}

section() { printf '\n## %s\n' "$1"; }

printf '# Stack profile for %s\n' "$(pwd)"

section "Languages by file count"
list_files \
  | sed -n 's/.*\.\([A-Za-z0-9+]*\)$/\1/p' \
  | grep -Ev '^(md|txt|json|lock|yaml|yml|toml|xml|svg|png|jpg|jpeg|gif|webp|ico|map|snap|csv|pdf|woff2?|ttf|eot|log|env|gitignore|gitkeep)$' \
  | sort | uniq -c | sort -rn | head -15

section "Manifests and lockfiles"
find_named -name package.json -o -name pnpm-lock.yaml -o -name yarn.lock -o -name package-lock.json -o -name bun.lockb -o -name bun.lock \
  -o -name deno.json -o -name deno.jsonc -o -name tsconfig.json \
  -o -name go.mod -o -name go.work \
  -o -name pyproject.toml -o -name requirements.txt -o -name setup.py -o -name setup.cfg -o -name Pipfile -o -name poetry.lock -o -name uv.lock \
  -o -name Cargo.toml -o -name pubspec.yaml -o -name melos.yaml \
  -o -name build.gradle -o -name build.gradle.kts -o -name settings.gradle.kts -o -name libs.versions.toml -o -name pom.xml \
  -o -name Package.swift -o -name Podfile -o -name '*.xcodeproj' \
  -o -name '*.csproj' -o -name '*.sln' -o -name global.json -o -name Directory.Build.props \
  -o -name Gemfile -o -name composer.json -o -name mix.exs -o -name build.sbt -o -name CMakeLists.txt -o -name Makefile -o -name justfile -o -name Taskfile.yml

section "Version pins"
for file in .nvmrc .node-version .python-version .ruby-version .tool-versions .java-version rust-toolchain rust-toolchain.toml .fvmrc .sdkmanrc; do
  if [ -f "$file" ]; then printf '%s: %s\n' "$file" "$(tr '\n' ' ' < "$file")"; fi
done
grep_pins() {
  local pattern="$1"; shift
  for file in "$@"; do
    if [ -f "$file" ]; then grep -HnE "$pattern" "$file" 2>/dev/null | head -5 || true; fi
  done
  return 0
}
# shellcheck disable=SC2046
grep_pins '^(go|toolchain) ' $(find_named -name go.mod)
# shellcheck disable=SC2046
grep_pins '"(node|engines|typescript|packageManager)"|"target"' $(find_named -name package.json -o -name tsconfig.json)
# shellcheck disable=SC2046
grep_pins 'requires-python|python_requires|target-version' $(find_named -name pyproject.toml -o -name setup.cfg)
# shellcheck disable=SC2046
grep_pins '^(edition|rust-version)' $(find_named -name Cargo.toml)
# shellcheck disable=SC2046
grep_pins '^  (sdk|flutter):' $(find_named -name pubspec.yaml)
# shellcheck disable=SC2046
grep_pins 'jvmToolchain|JavaVersion|languageVersion|kotlin|sourceCompatibility|<java.version>|<maven.compiler|spring-boot' $(find_named -name build.gradle -o -name build.gradle.kts -o -name pom.xml -o -name libs.versions.toml)
# shellcheck disable=SC2046
grep_pins 'swift-tools-version' $(find_named -name Package.swift)
# shellcheck disable=SC2046
grep_pins '<TargetFramework|<LangVersion|<Nullable' $(find_named -name '*.csproj' -o -name Directory.Build.props)
# shellcheck disable=SC2046
grep_pins '^ruby |"php"' $(find_named -name Gemfile -o -name composer.json)
# shellcheck disable=SC2046
grep_pins 'elixir:' $(find_named -name mix.exs)

section "Formatter, linter, type-checker, and test configuration"
find_named -name '.eslintrc*' -o -name 'eslint.config.*' -o -name '.prettierrc*' -o -name 'prettier.config.*' -o -name 'biome.json*' -o -name '.oxlintrc*' \
  -o -name '.golangci*' -o -name 'ruff.toml' -o -name '.ruff.toml' -o -name 'mypy.ini' -o -name '.flake8' -o -name '.pylintrc' -o -name 'pyrightconfig.json' -o -name 'tox.ini' -o -name 'pytest.ini' -o -name 'conftest.py' \
  -o -name 'rustfmt.toml' -o -name '.rustfmt.toml' -o -name 'clippy.toml' -o -name 'analysis_options.yaml' \
  -o -name 'detekt*.yml' -o -name '.editorconfig' -o -name 'ktlint*' -o -name 'checkstyle*.xml' -o -name 'spotless*' \
  -o -name '.swiftlint.yml' -o -name '.swiftformat' -o -name '.rubocop.yml' -o -name 'phpstan.neon*' -o -name '.php-cs-fixer*' -o -name '.credo.exs' -o -name '.formatter.exs' \
  -o -name '.clang-format' -o -name '.clang-tidy' -o -name 'jest.config.*' -o -name 'vitest.config.*' -o -name 'playwright.config.*' -o -name '.pre-commit-config.yaml' -o -name 'lefthook.yml'
if [ -f pyproject.toml ]; then
  grep -nE '^\[tool\.(ruff|black|isort|mypy|pyright|pytest|pylint)' pyproject.toml | sed 's/^/pyproject.toml:/' || true
fi

section "Contributor and agent instructions"
find_named -name AGENTS.md -o -name CLAUDE.md -o -name GEMINI.md -o -name CONTRIBUTING.md -o -name STYLEGUIDE.md -o -name 'STYLE*.md' -o -name '.cursorrules' -o -name 'copilot-instructions.md' -o -name '*.instructions.md' -o -name '*.mdc'
for dir in docs/adr docs/adrs adr doc/adr docs/decisions .claude/rules; do
  if [ -d "$dir" ]; then printf '%s/ (%s files)\n' "$dir" "$(find "$dir" -type f | wc -l | tr -d ' ')"; fi
done

section "CI workflows"
find_named -path '*/.github/workflows/*' -o -name '.gitlab-ci.yml' -o -name 'bitbucket-pipelines.yml' -o -name 'azure-pipelines.yml' -o -path '*/.circleci/*'

exit 0
