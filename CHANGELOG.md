# Changelog

## 1.1.0 (30 November 2026)

Default `loupe-review` is now 2.3.0. It adds `modern-*` warnings (legacy web patterns, each naming a Modern Web Guidance guide) to the findings; they are warnings only, so no existing gate changes. The action's own tests (clean, failing and unseen pages, on Linux and macOS) run against it.

## 1.0.0

First release. Runs loupe-review 2.1.1: keyboard walk, contrast, targets and stress modes, with baselines, on Linux and macOS runners.
