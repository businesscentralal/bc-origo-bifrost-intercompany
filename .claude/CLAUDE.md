# Extension: Bifrost Intercompany

## Customer
Bifröst (Origo) / AppSource

## Prefix
(none - objects use raw names with the mandatory `ori` suffix inside the `Origo.Bifrost.Intercompany` namespace)

## Namespace
Origo.Bifrost.Intercompany (tests: Origo.Bifrost.Intercompany.Test)

## Object ID Range
App:   10036785-10036884
Tests: 99900-99999

Allocated objects (record every new id here):

| Type | ID | Name |
|---|---|---|
| Codeunit | 10036785 | Intercompany Registration ori |
| Codeunit | 10036786 | Intercompany App Status ori |
| Permission set | 10036785 | BIFROST IC ori |
| Permission set | 10036786 | BIFROST ICFull ori |
| Permission set | 10036787 | BIFROST ICRead ori |
| Permission set extension | 10036788 | Intercompany Full Role ori |
| Permission set extension | 10036789 | Intercompany Read Role ori |
| Test codeunit | 99900 | Intercompany Scaffold Tst ori |
| Test permission set | 99901 | IC Scaffold Test ori |

The test permission set 99901 is named "IC Scaffold Test ori" because permission set names are limited to 20 characters.
It includes `Extension Management - Read`: the restricted tests need the indirect read on NAV App Installed App.

## Product Scope
Decided by the product owner on 28.12.2026:
- Message types for everything the standard intercompany functionality supports: partners and setup, sales and purchase
  documents, intercompany journals, inbox and outbox (send, accept, return, status).
- Invoices between departments in the same company: a posted sales invoice or credit memo becomes an Incoming Document in
  the same company, and from there a purchase invoice or credit memo. Standard intercompany does not cover this.
- **The process runs in playbooks (Bifrost Orchestrator), so deterministic AL code stays minimal.** The app holds the
  settings and small, single-purpose message types. When a step runs, in what order, with which approval and what
  happens after an error belongs to the playbook. No message type runs a whole process, and the app has no job queue
  flow of its own. Before adding a message type, check whether a Foundation type already does the step.
- The app has no code dependency on Bifrost Orchestrator; it depends on Bifrost Foundation only.
- Call the standard Business Central intercompany code. Do not copy it.
- An agent or a playbook may accept and send intercompany transactions. Documents and journals they create stay unposted.
- Partners in another environment use the connection set up in Business Central. The app makes no connection of its own.
- Departments can be identified in two ways, and both are supported: Responsibility Center (sender) with Ship-to Address
  (receiver), and a Department setup table.
- The receiver has a setting for whether amounts on the purchase document include VAT, and a cost account.
- All code is written for this app. Never copy code from a customer's repository.
- Message types only. This app publishes no API pages or API queries.
- New message types and parameters need the product owner's approval.

## Setup Notifications
Setup notifications live **only** on Bifröst Foundation's `Setup ori` page. This app never raises a `Notification` of its own.
It makes itself known to Foundation by subscribing to `App Registry ori.OnRegisterApps` and calling `AddApp` with this
app's module id, its display name and its setup page id (`0` while the app has no setup page). Follow
`app/src/Common/DimensionsRegistration.Codeunit.al` in Bifrost Dimensions.

## Target BC Version
28.x (application 28.0.0.0, platform 28.0.0.0, runtime 17.0)

## Source Control
Platform: GitHub
Organization: businesscentralal
Repository: bc-origo-bifrost-intercompany
Default branch: main

## Dependencies
- Bifrost Foundation (`7505e808-6e52-4b96-a328-82573391297a`, 28.0.26.0)
- No other app.

## Naming Rules
- Every object carries the `ori` suffix (AppSource mandatory affix), max 30 characters.
- The brand name "Bifrost" lives in the namespace, the app name ("Bifrost Intercompany"), the permission sets and
  user-facing captions - never as an object-name prefix.
- Message type names have three parts: `Intercompany.Entity.Action`.
- Icelandic captions use "Bifröst".

## Development Standards

This project follows the **Origo BC Development Standards** (https://github.com/OrigoSoftwareSolutions/bc-dev-standards).

Before writing any AL code, load the relevant skills: `origo-bc-al-coding-standards`, `origo-bc-test-writer`, `origo-bc-documentation-writer`.

Key rules always in effect:
- Namespace `Origo.Bifrost.Intercompany` at the top of every app file (`Origo.Bifrost.Intercompany.Test` in tests)
- XML documentation on every object and non-local procedure
- Bilingual captions (en-US + is-IS) on all user-facing text
- `SetLoadFields` where it pays (loops over wide tables); never omit a field that is read later
- `Format(guid, 0, 4)` for GUIDs, `Format(value, 0, 9)` / `Evaluate(var, text, 9)` for culture-invariant serialization
- Never use `Format()` / `Evaluate()` on enum values - use `.Names()`, `.Ordinals()`, `.AsInteger()`, `.FromInteger()`
- Implementation = code + tests + documentation (the contract chapters of `Msg Contract ori`)

## Development Environment
- Compile locally with alc.exe + CodeCop/UICop/AppSourceCop; AL-Go CI is the gate for AppSource affix rules (AS0011).
- `app/AppSourceCop.json` sets `mandatoryAffixes`/`mandatorySuffix` to `ori` and the supported countries.
- Reference implementation: Bifrost Dimensions (businesscentralal/bc-origo-bifrost-dimensions).

## Message Type Conventions
- One enum extension of Foundation's `Message Type ori` with one value per type, named `Domain.Entity.Action`. These
  keys are the published external API contract and must never be renamed or removed.
- Each type has an Impl codeunit implementing `Msg Interface ori`, `Msg Discovery ori` and `Msg Contract ori`, with
  `TableNo = "Message Argument ori"` and an `OnRun` that runs its own write, as in Bifrost Dimensions.
- Errors are returned as `status = Error` with a helpful message; never let an unhandled exception reach the API.

## Test App Rules
- The test app uses Bifröst Foundation's public API only. Run message types through the public `Dispatcher ori`.

