# Bifröst Intercompany

**App name:** Bifrost Intercompany
**Publisher:** Origo — **Version:** 28.0.0.0 — **Target:** Cloud (BC 28, runtime 17.0)
**App ID:** `37787fbf-9017-45df-8bde-4d19f04d429b` — **Test app ID:** `2689acf7-ed90-4831-83f1-9dee04715157`
**Object ID range:** 10036785–10036884 (tests 99900–99999) — **Namespace:** `Origo.Bifrost.Intercompany`

Bifrost Intercompany adds Bifröst message types for the standard intercompany functionality in Business Central:
partners and setup, sales and purchase documents, intercompany journals, and the inbox and outbox. It also covers
invoices between departments in the same company, where a posted sales invoice becomes an incoming document in the
same company. It is a feature app on Bifrost Foundation and depends on no other Bifröst app.

The process itself runs in playbooks in Bifrost Orchestrator. This app holds the settings and the single steps.

**Status:** scaffold. The app installs, registers itself with Bifrost Foundation and reports that no message types are available yet. Development has not started.

---

## Object ranges

| Object | Range |
| --- | --- |
| App (`app/`) | 10036785-10036884 |
| Test app (`test/`) | 99900-99999 |

---

## Documentation

All public documentation lives in the [businesscentralal/bifrost](https://github.com/businesscentralal/bifrost)
site repository and is published at <https://docs.bifrost.origo.is>.

| What | Where |
| --- | --- |
| Product documentation | <https://docs.bifrost.origo.is/en-us/intercompany/> |
| Bifröst documentation home | <https://docs.bifrost.origo.is> |
| Release notes | [CHANGELOG.md](CHANGELOG.md) |

---

## Dependencies

| App | ID | Publisher | Version |
| --- | --- | --- | --- |
| Bifrost Foundation | `7505e808-6e52-4b96-a328-82573391297a` | Origo | 28.0.26.0 |

---

## Repository layout

| Folder | Content |
| --- | --- |
| `app/` | The AppSource app (`Bifrost Intercompany`), registration, app status and permission sets; no message types yet |
| `test/` | Test app (`Bifrost Intercompany - Tests`) |
| `tools/` | Pipeline guard scripts |
| `.AL-Go/`, `.github/`, `.alpaca/` | AL-Go for GitHub / COSMO Alpaca pipeline configuration |
