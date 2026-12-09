#!/usr/bin/env bash
set -euo pipefail

# Finds the documentation a dependency ships with on this machine (README,
# CHANGELOG, migration and upgrade guides, docs and example folders), so the
# idioms of a version newer than the skill's references can be learned from
# the installed package itself, without network access. Read-only.
#
# Usage: find-package-docs.sh <package>...   run from the project root
#   e.g. find-package-docs.sh flutter_bloc go_router
#        find-package-docs.sh next @tanstack/react-query
#        find-package-docs.sh github.com/go-chi/chi

if [ "$#" -eq 0 ]; then
  echo "usage: $0 <package>..." >&2
  exit 2
fi

package_dirs() {
  local package="$1" base version cache
  [ -d "node_modules/$package" ] && echo "node_modules/$package"
  [ -d "vendor/$package" ] && echo "vendor/$package"

  # The resolved package config points at the exact version the project uses,
  # wherever the pub cache lives (PUB_CACHE, FVM, Puro).
  if [ -f .dart_tool/package_config.json ]; then
    grep -oE "\"rootUri\": *\"file://[^\"]*/$package-[0-9][^\"]*\"" .dart_tool/package_config.json 2>/dev/null \
      | sed -E 's|.*"file://([^"]*)"|\1|' | head -1
  fi

  # `go list` resolves the module version the project's go.mod selects. Docs
  # from another cached version would describe the wrong API, so they are only
  # mentioned, never listed as the package's docs.
  if [ -f go.mod ] && command -v go >/dev/null 2>&1; then
    version="$(go list -m -f '{{.Version}}' "$package" 2>/dev/null || true)"
    cache="$(go env GOMODCACHE 2>/dev/null || true)"
    if [ -n "$version" ] && [ -d "$cache/$package@$version" ]; then
      echo "$cache/$package@$version"
    elif [ -n "$version" ]; then
      echo "note: $package@$version is not downloaded; run \`go mod download $package\` to read its docs." >&2
    fi
  fi

  for base in .venv venv; do
    if [ -d "$base" ]; then
      find "$base" -maxdepth 5 -type d -path '*site-packages/*' \( -iname "$package" -o -iname "${package//-/_}-*.dist-info" \) 2>/dev/null
    fi
  done

  # Cargo and Bundler caches keep every downloaded version, so the lockfile
  # decides which one the project uses.
  if [ -f Cargo.lock ] && [ -d "$HOME/.cargo/registry/src" ]; then
    version="$(awk -v name="$package" '$1 == "name" && $3 == "\"" name "\"" { getline; gsub(/"/, "", $3); print $3; exit }' Cargo.lock)"
    if [ -n "$version" ]; then
      find "$HOME/.cargo/registry/src" -mindepth 2 -maxdepth 2 -type d -name "$package-$version" 2>/dev/null | head -1
    fi
  fi

  if [ -f Gemfile.lock ] && command -v gem >/dev/null 2>&1; then
    version="$(awk -v name="$package" '$1 == name && $2 ~ /^\([0-9]/ { gsub(/[()]/, "", $2); print $2; exit }' Gemfile.lock)"
    for base in vendor/bundle "$(gem env gemdir 2>/dev/null || true)"; do
      if [ -n "$version" ] && [ -d "$base" ]; then
        find "$base" -maxdepth 4 -type d -path "*/gems/$package-$version" 2>/dev/null | head -1
      fi
    done
  fi
  return 0
}

found=0
for package in "$@"; do
  while IFS= read -r dir; do
    [ -n "$dir" ] || continue
    found=1
    printf '%s\n' "$dir"
    find "$dir" -maxdepth 2 \( -iname 'README*' -o -iname 'CHANGELOG*' -o -iname 'CHANGES*' -o -iname 'HISTORY*' -o -iname 'NEWS*' \
      -o -iname 'MIGRATION*' -o -iname 'MIGRATING*' -o -iname 'UPGRADING*' -o -iname 'UPGRADE*' -o -iname 'BREAKING*' -o -iname 'METADATA' \) -type f 2>/dev/null \
      | sort | sed 's/^/  /'
    for sub in doc docs example examples; do
      if [ -d "$dir/$sub" ]; then printf '  %s/ (%s files)\n' "$dir/$sub" "$(find "$dir/$sub" -type f | wc -l | tr -d ' ')"; fi
    done
  done < <(package_dirs "$package" | sort -u)
done

[ "$found" -eq 1 ] || echo "No local copy found for: $*. Install dependencies first, or use the official documentation."
