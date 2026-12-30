# Optional SibApp purchases

**Release state — disabled.** Lexicon Realms remains free. No paid package, commercial plan, real price, OTP provider, server deployment or merchant token is included. This work does not change the submitted 1.0.0 build. Existing gift codes and free offline play require no billing account.

## Distribution and entry point

Open Home and tap the shopping bag, or use Settings → Store & Premium. The single selection in `providerFor` is made before any payment channel is created.

| Build | Payment capability |
| --- | --- |
| Android, default or `BILLING_DISTRIBUTION=bazaar` | CafeBazaar, subject to availability, RSA verification and SKU pricing |
| iOS, `--dart-define=BILLING_DISTRIBUTION=sibapp` | SibApp only after a real `BillingBackend` is registered before billing setup |
| Other combinations, web, unconfigured iOS | Previous local access and gifts only |

The iOS application is `com.lexiconrealms.lexiconRealms`. Set the merchant callback scheme to **lexiconrealms-sibapp** only for an authorized test build. The native bridge constructs `sibapp://package_purchase?package=PACKAGEID&developer_payload=NONCE` from two restricted identifiers. The URL must return as `lexiconrealms-sibapp://?purchase_id=PURCHASEID`. SceneDelegate checks shape, discards the ID and signals a refresh. The URL never proves payment, selects a wallet, names a benefit or triggers a subscription cancellation. A lost callback is recoverable through startup, resume, Check again or Restore. The application has no other deep-link routes. Automatic Flutter routing is off to prevent the callback appearing on the unknown-route screen.

## What must be supplied before activation

1. Obtain owner-approved products, benefits, currencies, package IDs, terms, language-specific titles and test authorization. Keep the **app itself free**. The audited merchant panel had zero packages and an empty callback. Arrange official no-charge testing through SibApp, potentially via dev@sibapp.com. Do not send live charges or irreversible cancellation requests for QA.
2. Provision a separate authenticated TLS service with persistent transactional storage, backups, isolated test and production environments, fixed outbound IP allowlisted by SibApp for consumption, and a server-only application token from a secret manager. Arianet remains a user-save service. No billing API, phone list or payment ledger is added to it.
3. Implement the deployment's verified-phone identity adapter, session expiry and logout, consent records, wallet binding and abuse controls. After explicit Buy or Restore consent, verify ownership using an approved OTP service. Bind one opaque subject and installation wallet to the verified session. Derive `Principal` exclusively from that session. Never accept a buyer ID, wallet reassignment, phone, package, price, reward or receipt from a public request as proof. Rate-limit OTP, history and checkout operations. Disable logging of URLs, payloads, headers and identifiers at the application, tracing, proxy and error-reporting layers. Encrypt storage and backups, minimize retention and restrict support access.
4. Implement `server/billing/sibapp.py::Contract` from authenticated **observed** test responses. The [guide](https://developer.sibapp.com/saleTutorial), [collection](https://sibapp.com/files/documents/inapp_purchase/sibapp.postman_collection.json) and illustrative [validation](https://sibapp.com/files/documents/inapp_purchase/validate_response.txt), [subscription](https://sibapp.com/files/documents/inapp_purchase/subscription_response.txt), [consumption](https://sibapp.com/files/documents/inapp_purchase/consume_response.txt) and [history](https://sibapp.com/files/documents/inapp_purchase/by_phone_number_response.txt) samples do not establish all wire semantics. No default decoder guesses success. Obtain the actual package envelope, availability/type/period fields, currency and units, confirmation of the charged amount, UTC time conversion, error bodies, refund/revoke/nonrenewal signals, renewal identity and payload continuity. Verify whether discounted and renewed prices differ from the original quote. If proof is unavailable, keep settlement blocked.
5. Connect the host to the service methods below. Verify real device returns and relaunch, absent SibApp, wrong accounts, wrong applications, delay, duplicate notification, timeout, price change, revocation, expired subscriptions, restoration on another device and lost consume response. Complete an iOS build and signed private test before enabling any package. The Linux widget harness does not exercise UIKit, Keychain or the actual store.

## Host contract and ledger

`server/billing` is an importable Python standard-library service core, with **no HTTP listener**. Implement the trusted host and Flutter `BillingBackend` against the same authenticated service. Use HTTPS with standard certificate and hostname verification, bounded requests, no bearer forwarding on redirect and device-only secure session storage. Passive session lookup must be local, noninteractive and tied to the current account. Emit accountChanges on identity changes and invalidate sessions on authorization failure. Do not replay an old user’s cached response.

| Operation | Input | Result |
| --- | --- | --- |
| `offers()` | No identity or phone | Enabled, available normalized offers. No personalized information. |
| `checkout(principal, sku, quote)` | Selected SKU and exact displayed quote digest | Current server-generated nonce, subject, SKU, package and quote. Persist before opening SibApp. |
| `reconcile(principal)` | Authenticated session only | Authoritative full snapshot with subject, increasing revision, server time, settled nonces and verified grants. |
| `acknowledge(principal, pid)` | Verified transaction ID after durable credit | Revalidate, persist acknowledgement, then consume. Repeat only through reconciliation. |

Return generic errors on invalid input, storage failures, malformed responses, revision conflicts or timeouts. Never substitute an empty successful snapshot for an outage. Serialize settlement per subject in the service worker. Use one SQLite connection per worker on one durable host, with bounded retries on contention. Use the same uniqueness constraints and transaction semantics in a managed database for horizontal scale. Acknowledgements use a short consume lease. Reconcile against the provider before retrying an ambiguous POST. Schedule retries for acknowledged rows with expired leases through the authenticated account service.

The transport targets `https://api.sibapp.net/api/v1` using JSON and a server-held Secret-Key. It accepts only HTTP 200 JSON objects, unique keys, bounded response size, complete one-based pages of 50 with consistent counts and no duplicate IDs. These are conservative acceptance constraints, **unconfirmed** until tested against SibApp, including empty results and page numbering. The package adapter must derive the price label and integer amount from the same authoritative value. Match `target.price`, never the placeholder package name. Verify application `599ab7a0-3c81-4502-8976-ac3fcf307184`, package, purchase ID and server nonce against both phone history and detail. A missing package in subscription detail is accepted only with the package verified in history. Unknown payloads do not mint orders. Missing known receipts cause a retry, never inferred refunds. New consumed receipts, inconsistent pages or impossible dates stop settlement.

## Catalog and access rules

Construct an immutable `Catalog(version, tuple_of_products)` from private, reviewed deployment configuration. Begin with `Catalog(1, ())`. No public admin endpoint exists. Use least privilege, audited changes, increasing versions, unique stable SKU and package IDs, and a new SKU/package for changed benefits. Never reuse retired IDs. Products default to disabled. The enabled intersection with live packages determines the list, with no configured product-count ceiling. Prices and periods come only from the provider. The normalized currency allowlist is IRR/IRT, and the adapter must explicitly confirm units. Reject unsupported currency or term. In-flight orders retain their immutable offer even after retirement.

| Kind | Term | Benefit |
| --- | --- | --- |
| consumable | purchase | Positive configured coin and/or gem count, once per verified receipt |
| lifetime | purchase | Existing permanent Premium entitlement |
| subscription | 1–11 months or yearly normalized to 12 | Premium while the verified start is inclusive and end is exclusive |

Multiple plans may coexist. Each has its own period. Premium is the union of active intervals and any permanent pass or gift. Time is neither stacked nor prorated. A current SKU is marked owned. Lifetime access suppresses repeat premium purchases. Changing plans does not cancel the old plan. A nonrenewing plan continues to its paid end. Manage renewals and cancellations in SibApp. A later verified end for the same purchase updates access. An explicit verified revocation removes only its own grant and is terminal. A disappearing or re-keyed renewal, unexpected price or earlier end needs provider resolution. No invented premium content, recurring currency grants or automatic clawback of spent balances are included. Refunds of delivered currency require an audited support decision.

SibApp snapshots and pending state are scoped to installation and authenticated subject in secure storage. Cached access lasts at most 24 hours after verification and never beyond the paid end. A device clock outside tolerance can block refresh. The cache is an offline convenience, not tamper-proof server authorization. Dismissing a pending notice does not cancel the order. The ledger can settle a later matching receipt. Consumables go only to the original wallet. A lost device with an unacknowledged grant requires ledger review before any transfer. Reinstalling must create a new wallet identity. Never auto-replay a spent pack on restore.

## Local guarantees and limitations

Mobile profile and Bazaar entitlement saves read legacy preferences until first SQLite write, then use app-owned metadata preserved across dictionary updates. The progression queue commits the updated profile and a provider-scoped transaction fingerprint in one SQLite transaction. No stream listener applies currency. A retried credit is a no-op even if the previous acknowledgement was lost. Bazaar revalidates pending signed data, retains processed legacy IDs and never consumes before durable credit. Old versions that already deleted their pending record but lost the reward cannot be repaired automatically without evidence. A fully deleted save, multiple independent devices and explicitly replacing a save from cloud are outside the local transaction guarantee. Cloud saves contain normal gameplay balances only. They are not a cross-device billing ledger.

## Repeatable checks

```sh
python3 -B -m unittest -v server.billing.test_ledger
flutter analyze --no-fatal-infos
flutter test --no-pub --reporter expanded test/billing test/cloud/cloud_sync_repository_test.dart
flutter test --no-pub --dart-define=BILLING_DISTRIBUTION=sibapp test/billing/store_entry_test.dart
```

Add `--dart-define=STORE_CAPTURES=/absolute/existing/directory` to the last command to capture the real Home → Store route. The configured screens use synthetic test-only records and a fake launcher. Provider credentials and live commercial values must never enter those fixtures.
