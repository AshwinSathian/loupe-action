# Changelog

## 2.3.0 (19 December 2026)

Default `loupe-review` is now 3.2.0. Existing finding ids and baselines are unchanged. 3.2.0 adds measured failures (colour-only inline links, a missing or mismatched `lang`) and warnings (right-to-left text without `dir`, letter-spacing on cursive scripts), so a step with `fail-on` can fail on a page that passed before; run once with `--update-baseline` to accept them. The action's inputs are the same.

## 2.2.0 (18 December 2026)

Three inputs for options `loupe-review` gained in 3.1.0, and one output.

- **`sitemap`** and **`max-pages`** check the pages a sitemap lists. `urls` may now be empty when `sitemap` is set.
- **`axe`** also runs axe-core from your project's `node_modules` and merges its violations. axe-core is not bundled; without it the step stops with exit code 2.
- **`sarif`** writes a SARIF 2.1.0 file, and the new `sarif` output holds its path, for `github/codeql-action/upload-sarif`.

## 2.1.0 (18 December 2026)

Default `loupe-review` is now 3.1.0. Baselines and finding ids are unchanged from 3.0.0. The action's inputs are the same.

## 2.0.0 (18 December 2026)

Default `loupe-review` is now 3.0.0. **Baselines must be re-created:** finding ids changed in 3.0.0, so a baseline written by `loupe-review` 2.x stops the step with exit code 2 and says to run `--update-baseline`. Write a new one with `npx -y loupe-review@3 <urls> --baseline loupe-baseline.json --update-baseline` on the runner image the check uses. To stay on the old checks, keep `@v1` or set `version: 2.4.3`. The action's inputs and outputs are unchanged. The action's own tests run against 3.0.0.

## 1.1.1 (17 December 2026)

Default `loupe-review` is now 2.4.3. Its command-line checks are unchanged since 2.3.0; it runs on Playwright 1.66.0 (was 1.64.1), so the runner downloads that version's Chromium. The action's own tests run against it.

## 1.1.0 (30 November 2026)

Default `loupe-review` is now 2.3.0. It adds `modern-*` warnings (legacy web patterns, each naming a Modern Web Guidance guide) to the findings; they are warnings only, so no existing gate changes. The action's own tests (clean, failing and unseen pages, on Linux and macOS) run against it.

## 1.0.0

First release. Runs loupe-review 2.1.1: keyboard walk, contrast, targets and stress modes, with baselines, on Linux and macOS runners.
