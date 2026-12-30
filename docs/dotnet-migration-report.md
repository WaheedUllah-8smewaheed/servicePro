# ServicePro .NET 10 migration report

**Decision on 2026-12-30 — Hold cutover.** The ten implementation units are present. Offline comparisons passed for the backend declarations tested. One client compatibility issue remains, and neither API nor the deployed schema has been exercised. No deployment, data changes, archive or legacy deletion occurred.

## Reproducing the audit

From the workspace root with .NET 10 and restored packages, run the following commands.

```powershell
dotnet build servicehub/ServiceHubApi/ServiceHubApi.sln -c Release --no-restore
dotnet run --project servicehub/ContractChecks -c Release --no-build -- --matrix
```

The second command runs a console verifier independently of test discovery. Omit `--matrix` for read-only checks. The flag regenerates the [operation and table inventory](contract-inventory.md). The checker returns 0 for a clean comparison, 1 for check failures and 2 for unresolved client compatibility issues. This run returned **2**. It uses the compiled assembly, EF relational metadata without a connection string, local source files, synthetic DTOs and temporary in-memory credentials. It never starts the API.

## Evidence and limits

| Area | Result | Still outstanding |
| --- | --- | --- |
| .NET 10 | Release build passed with no errors or warnings. Scoped formatting passed. | Run the integration suite when isolated runtime checks are permitted. |
| API | 38 Django method, path and anonymous-access declarations matched. Nine additional authenticated routes represent Django staff actions. | Verify object ownership, staff and role checks, HTTP status, validation details and pagination on real responses. Django admin HTML is not replaced by these routes. |
| Schema | 17 application tables and 151 column names matched. Type and nullability matched for all 128 explicit fields. | Verify installed migrations, actual types, defaults, indexes, foreign keys, sequences, row totals and ledger balances. Generated IDs, join fields and inherited fields received name checks only. |
| Flutter | Both catalogs declare 31 paths. The main tree had 36 direct calls and 169 JSON key references. The nested tree had 29 calls and 147 key references. | The checker uses source patterns and groups related DTO keys by file. Some envelope keys use fixed expectations. It does not prove payload types, null handling or UI behavior. The nested tree lacks the separate payments data source. |
| Auth | Synthetic JWT refresh and token-kind checks passed. Padded and legacy unpadded password round trips passed. OTP generation now uses the system cryptographic RNG. Fixed codes require Development and echoing codes also requires Application__Debug. | Verify Django-issued credentials, token lifetimes, inactive accounts, OTP expiry, retry limits and delivery. No SMS provider was identified. |
| Wallet, payments and privacy | Checked money formatting, proof omission, multipart names, error shape and private-field exclusions on public profiles. | Verify database locks, concurrent awards, duplicate transfers, refunds, cash confirmation and rollback. Live payment providers remain unconfigured. |
| Docs, media and seed | Swagger, ReDoc, schema and media declarations reviewed. Seed fixtures compared to source. No seeding performed. | Render both UIs, test negotiation, confirm permissions for stored images and run repeat-seed tests only in an isolated disposable fixture. |
| Dependencies | Compared 43 resolved NuGet packages against local advisory data dated 2026-12-29. No matches across 20 applicable version ranges. | Refresh the advisory feed before release. The cache comparison excludes the shared runtime, Flutter, Python and CDN assets. |

The checked-in history has 15 numbered application migrations across seven apps. Preserve all of them, including wallet 0004 and the platform account seed and rebrand migrations. Django framework, session, permission and admin history remain outside the EF application model. The comparison uses the current source tree. No pre-migration snapshot or live data reconciliation was established by this run.

## Worker verification blocker

The nested client in `servicehub/mobile/lib` sends `selfie` and reads an optional field of the same name. Django and .NET require `business_photo` for new verification submissions and both omit selfie from owner responses. A missing optional response field alone does not prevent parsing. The missing business photo prevents initial verification. The main client already uses the business-photo field.

The migration boundary preserves both Flutter trees. Resolve the nested client's picker, labels, multipart field and response mapping together in a client change before cutover. Verify that a new worker can submit both CNIC sides and a business photo, and that only the intended public photo appears. Never substitute a selfie for a public business photo.

## Conditions for a future switch

1. Keep Django serving existing traffic. Preserve the source, configuration history, migrations, deployment assets and both media stores. Confirm recoverable backups and a tested rollback before any switch.
2. Resolve the client blocker. When permitted, compare both backends on isolated synthetic fixtures using mock SMS and payment providers. Exercise customer, worker, staff, inactive and anonymous identities. Compare success and error payloads, upload visibility, and job, offer, payment, wallet and review transitions. Include concurrent changes and failed transactions.
3. Obtain approval for read-only schema and record reconciliation. Confirm all required migrations, including wallet top-ups, and reconcile balances and transaction totals. Stop on unexplained drift. No schema reset, automatic migration or production seeding is part of this plan.
4. Configure connection and JWT signing secrets externally. Review token continuity and rotation. Disable debug behavior and restrict simulation endpoints before accepting real payments. Production needs a separate media delivery policy for identity and proof files, with access to both old and new uploads. ReDoc currently needs jsDelivr. Hosting and provisioning remain out of scope.
5. After acceptance, stage read traffic first and keep a single writer for financial and job transitions. Proceed only with matching outcomes. On authorization, ledger, media or contract discrepancies, pause new writes, reconcile in-flight requests and route traffic back to the preserved Django release. Do not replay financial writes or restore an older database over newer records.
6. Retire legacy code only after operational acceptance, rollback review and a separately authorized cleanup decision. Keep migration history and audit evidence recoverable.
