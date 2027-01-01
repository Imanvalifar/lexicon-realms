# Web release pipeline

- Development (test-only): https://dev.lexiconrealms.ir (GitHub Pages).
- Production: https://app.lexiconrealms.ir (existing Cloudflare Pages project `lexicon-realms`).
- No production credentials are available to the development job. No paid plan is needed.

## Release flow

The existing Flutter release checks run on pull requests and main. Only a successful main run can deploy. The workflow builds the release once, saves a SHA-256-checked archive and a per-file manifest, and publishes the same site directory to development. It compares critical live files byte-for-byte, verifies the commit, opens the actual Flutter app in Chrome, records first-frame time and saves a screenshot. Full guest onboarding/gameplay and slow-network testing should also be checked before approval; an initial first frame is not proof every feature works.

The owner reviews the candidate at the development URL and the GitHub Actions run. Dev is for isolated guest QA only: do not use production accounts, make payments, or exercise real customer data. Guest storage is separate by origin; a separate cloud test backend is outside this setup. Do not advertise the development URL as the live service.

## Edge propagation

After each publish, both sites must return HTTP 200 and exactly match the locally verified files in a single pass. The sealed `index.html` is compared against the canonical homepage `/` on both origins, since Cloudflare Pages redirects explicit `/index.html` requests. Other critical assets still require HTTP 200 at their exact paths; redirects are not accepted as verification. The check covers release metadata, the checksum list, HTML, Flutter bootstrap and application, the database worker, SQLite and CanvasKit WASM, vocabulary and sound scripts. A stale HTTP 200 triggers the same bounded retry as a network error. Each pass uses a fresh run/attempt/probe query and requests revalidation over HTTPS. Delays start at two seconds and double up to 30 seconds. At most 12 passes fit within the four-minute deadline, with a 60-second limit per transfer. Run `bash tool/test_verify_web_release.sh` for the offline regression.

A failed post-publish check can mean the deployment already happened. Compare the live files with the exact archived candidate before considering another deployment. Never redeploy an older release just to turn a historical job green. Before promotion the live staging manifest and checksum list must still match, and main is checked again after those requests.

## Required repository settings

1. Settings → Pages: Source **GitHub Actions**, custom domain `dev.lexiconrealms.ir`; enforce HTTPS once certificate issuance completes. DNS CNAME `dev` points to `imanvalifar.github.io`. Do not change the app CNAME, mail records, or nameservers.
2. Settings → Environments → `github-pages`: restrict deployments to main. No Cloudflare credentials or production secrets.
3. Settings → Environments → `production`: required reviewer **Imanvalifar** only, administrators cannot bypass protection, selected branch `main` only, no tags. Self-review is permitted so the sole owner can approve a run initiated by their push.
4. Production environment only: `CLOUDFLARE_PAGES_API_TOKEN` secret with the minimum account-level Pages Edit permission necessary to deploy the existing project; no DNS, billing, other-account or admin scope. Add `CLOUDFLARE_ACCOUNT_ID` as a production environment variable. Never put this token in repository-level secrets, dev, code, artifact or logs. Cloudflare Pages tokens are account-scoped, so rotate/revoke when no longer needed.
5. The repository Actions variable `WEB_PRODUCTION_ENABLED` stays unset or false until the protected environment and secret are verified. Enable once after setup, not as a substitute for the per-release approval.

## Approve or reject

Open Actions → Flutter release checks → the successful development candidate → Review deployments → production. Inspect the linked stage app and commit SHA. The owner selects Approve and deploy for that exact run; rejecting, canceling, or leaving it pending does not publish. New main commits supersede pending older runs. The production job rechecks the current main SHA and exact live dev manifest after approval, downloads and verifies the archived bytes, deploys to Cloudflare without rebuilding, and verifies the production bytes. If a candidate becomes stale or staging differs, it fails closed.

A failed verification stops the release. For rollback, the owner reviews/approves the specific prior successful deployment in Cloudflare's deployment history; avoid rebuilding an older commit blindly, and verify afterward. Never weaken the approval rule to force a deploy.

If the workflow's build-only first-frame test cannot run (e.g. transient HTTPS provisioning), retain the candidate and rerun the failed job after DNS/HTTPS is healthy. For a changed candidate or full rebuild, start a fresh run and review the new artifact; do not approve against an old screenshot.

## Web startup and offline checks

Use `python3 tool/build_web_release.py` and serve `web_release/` over HTTPS or loopback. Flutter chooses a local Chromium or universal CanvasKit runtime. The builder versions the boot files, database worker, SQLite and lazy scripts using their content hashes. Script integrity verifies the seed and audio before execution. Drift decides whether the browser database needs an initial seed. Retry keeps that request pending so a failed download cannot initialize an empty dictionary.

The Flutter 3.50.4 generated worker unregisters itself. The staged site registers `offline.js` after the first frame instead. It uses normal fetch and only tries the exact static URL in the browser HTTP cache on network failure. It does not precache the dictionary or intercept release manifests or API traffic. Offline reload therefore depends on previously visited assets still being cached. Clearing site data removes local progress. Test a new guest, a returning guest with only the HTTP cache cleared, an interrupted seed, and a warm offline reload before approving.

Flutter bundles Roboto locally. Additional on-demand web fallbacks under `web/fonts/` use SIL OFL Noto Color Emoji v39 and Noto Sans Symbols 2 v25 (Fontsource packages 5.2.12 and 5.3.1). They are subset to symbols from the app and compact vocabulary. Keep the adjacent licenses. On Flutter or content upgrades, check the engine's `font_fallback_data.dart` paths and exercise both languages, the game board and the console for missing glyphs.

## Protected Dev guest starter

The ordinary release command omits the installer. The builder writes `release.json` with the source run, commit, compiled mode, dictionary identity and site digest. Sealing and both downstream checks require the standard Dart entry and an empty installer section. The staging smoke and production jobs verify the archive against the digest from the original verification job before extracting it. Existing owner approval and live byte comparisons still apply.

Only a same-repository pull request from `qa/p0-starter-capability-guard` runs the separate `dev-guest-artifacts` job after verification. Its runner has read-only repository access, no deployment environment and no production credentials. It uploads `dev-guest-pair-<run>-<attempt>` for review. The pair contains `dev-guest-trial.tar.gz`, `dev-guest-rollback.tar.gz` and `dev-guest-pair.json`. Each archive contains its own named site directory and mode-specific JSON manifest. Both target `https://dev.lexiconrealms.ir/` only. The trial requires `LEXICON_DEV_GUEST_STARTER=true` and a top-level visit to the exact root URL. Other hosts, frames, query strings and fragments are excluded.

A clean browser must still complete guest onboarding, skip placement, receive the supported A1 campaign recommendation and explicitly choose Continue Adventure. A saved profile, review state, cloud session or uncertain eligibility takes the full path. Only Drift's new-file callback can reserve the starter. The local recovery key contains the release integrity value only. The database metadata controls promotion. Home, review and cloud access wait for the full dictionary.

### Verify the pair before requesting a trial

With the pinned Flutter dependencies restored, run the following from a clean checkout. Both builds include startup recovery and use separate directories under `build/dev-guest/`.

```sh
python3 -B tool/build_web_release.py --dev-guest-rollback
python3 -B tool/build_web_release.py --dev-guest-starter
python3 -B tool/web_artifact.py package-dev build/dev-guest
python3 -Bu tool/test_worker_promotion.py --artifact-pair
```

Packaging verifies both archives after extraction, including the exact full-seed SHA-256, SQLite schema and complete set of verified recovery parts. Chromium checks that the archived trial refuses installation on loopback. The normal QA entry saves a first answer during an interrupted download. The archived installer-off build must complete recovery on the same origin before QA reopens and checks the saved profile, answer, session and mastery. The existing `--guest` and `--bridge` checks run separately.

A Dev trial requires later explicit owner authorization. Before any switch, compare all three files against the SHA-256 values in the successful job summary, confirm the head and tested commit, and retain the matched rollback archive beyond the 30-day artifact retention period if needed. Confirm that older Dev tabs or cached builds without recovery checks are out of use. Keep ordinary releases off Dev during an active trial.

For rollback, use the retained installer-off archive from that pair. Reload on the same Dev origin and verify the saved profile, answer and full curriculum. If access is denied, the writer is busy or a digest differs, restore access and the matching assets and retry. Preserve site data. Complete pending installations before changing dictionaries or provide a separate migration.
