#!/usr/bin/env bash
# Runs loupe on the listed URLs. Every input arrives as an environment variable and is passed to loupe as
# one argument in --name=value form, so a value can never be read as another option.
set -uo pipefail

dir="${RUNNER_TEMP:?}/loupe-review"
bin="$dir/node_modules/.bin/loupe"

# Inputs are echoed only after control characters are replaced, so a value cannot add a workflow command.
clean() { printf '%s' "${1//[$'\r\n']/ }"; }

# Invalid input: report exit code 2 as an output, so a later step can tell this from a missing run.
bad() {
  echo "::error title=Loupe Review::$1"
  echo "exit-code=2" >> "$GITHUB_OUTPUT"
  exit 2
}

[ -x "$bin" ] || bad "loupe is not installed; the install step did not run"

urls=()
while IFS= read -r line; do
  line="${line%$'\r'}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [ -z "$line" ] && continue
  if ! [[ "$line" =~ ^https?://[^[:space:]]+$ ]]; then
    bad "each url must start with http:// or https:// and contain no spaces"
  fi
  urls+=("$line")
done <<< "${LOUPE_URLS:-}"
sitemap="${LOUPE_SITEMAP:-}"
if [ -n "$sitemap" ] && ! [[ "$sitemap" =~ ^https?://[^[:space:]]+$ ]]; then
  bad "sitemap must start with http:// or https:// and contain no spaces"
fi
if [ "${#urls[@]}" -eq 0 ] && [ -z "$sitemap" ]; then
  bad "urls is empty and no sitemap is set"
fi
max_pages="${LOUPE_MAX_PAGES:-}"
if [ -n "$max_pages" ]; then
  [ -n "$sitemap" ] || bad "max-pages needs sitemap"
  [[ "$max_pages" =~ ^[1-9][0-9]{0,3}$ ]] || bad "max-pages must be a whole number from 1 to 9999, got '$(clean "$max_pages")'"
fi
for flag in "axe:${LOUPE_AXE:-false}" "sarif:${LOUPE_SARIF:-false}"; do
  [[ "${flag#*:}" =~ ^(true|false)$ ]] || bad "${flag%%:*} must be true or false, got '$(clean "${flag#*:}")'"
done

timeout_ms="${LOUPE_TIMEOUT:-30000}"
[[ "$timeout_ms" =~ ^[1-9][0-9]{0,8}$ ]] || bad "timeout must be a whole number of milliseconds from 1 to 999999999, got '$(clean "$timeout_ms")'"
if [ -n "${LOUPE_BASELINE:-}" ] && [ ! -f "$LOUPE_BASELINE" ]; then
  bad "baseline file not found: $(clean "$LOUPE_BASELINE") (write one with: loupe <url> --baseline <file> --update-baseline)"
fi

# One directory per invocation, so a second run in the same job cannot overwrite or leak into the first.
out="$(mktemp -d "$dir/out.XXXXXX")"
md="$out/loupe.md"
json="$out/loupe.json"
sarif="$out/loupe.sarif"

args=(${urls[@]+"${urls[@]}"} "--md=$md" "--json=$json" "--only=${LOUPE_ONLY:-measure,interact,stress}" "--browser=${LOUPE_BROWSER:-chromium}" "--timeout=$timeout_ms")
[ -n "${LOUPE_WIDTHS:-}" ] && args+=("--widths=$LOUPE_WIDTHS")
[ -n "${LOUPE_WAIT_FOR:-}" ] && args+=("--wait-for=$LOUPE_WAIT_FOR")
[ -n "${LOUPE_STORAGE_STATE:-}" ] && args+=("--storage-state=$LOUPE_STORAGE_STATE")
[ -n "${LOUPE_BASELINE:-}" ] && args+=("--baseline=$LOUPE_BASELINE")
[ -n "${LOUPE_FAIL_ON:-}" ] && args+=("--fail-on=$LOUPE_FAIL_ON")
[ "${LOUPE_ALLOW_ERROR_STATUS:-false}" = "true" ] && args+=("--allow-error-status")
[ -n "$sitemap" ] && args+=("--sitemap=$sitemap")
[ -n "$max_pages" ] && args+=("--max-pages=$max_pages")
[ "${LOUPE_AXE:-false}" = "true" ] && args+=("--axe")
[ "${LOUPE_SARIF:-false}" = "true" ] && args+=("--sarif=$sarif")

"$bin" "${args[@]}"
code=$?

if [ "${LOUPE_SUMMARY:-true}" = "true" ] && [ -f "$md" ] && [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  cat "$md" >> "$GITHUB_STEP_SUMMARY"
fi

# Paths are outputs only if loupe wrote the file (it does not when it fails before the report).
{
  [ -f "$md" ] && echo "markdown=$md"
  [ -f "$json" ] && echo "json=$json"
  [ -f "$sarif" ] && echo "sarif=$sarif"
  echo "exit-code=$code"
} >> "$GITHUB_OUTPUT"

if [ "$code" -eq 1 ]; then
  echo "::error title=Loupe Review::findings at the fail-on level. See the job summary."
elif [ "$code" -ne 0 ]; then
  echo "::error title=Loupe Review::loupe exited with code $code (usage, page load or browser error)."
fi
exit "$code"
