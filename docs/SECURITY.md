# Security, privacy, and public-repository boundary

## Protected assets and threat model

Protect credentials, tenant conversations and locations, private uploads, scientific integrity, source availability, and reproducible provenance. Threats include prompt injection in retrieved documents, cross-tenant reads, SQL/URL injection, leaked signed URLs, malicious raster archives, source revisions, poisoned QA metadata, unsafe tool selection, and accidental publication of legacy material.

This repository is new and independent. Never read/import legacy configuration as a shortcut, connect to an existing Supabase project, or copy private source. A future hosted deployment must use an explicitly designated isolated project and separate credentials. Initial documentation work authorizes neither production migration nor public push.

## Secrets and publication

Keep `.env` and downloaded assets ignored. `.env.example` carries names with empty values. No API keys, personal email addresses, owner home paths, access tokens, real connection strings, or signed URLs belong in commits, fixtures, screenshots, or issue text. Source request URLs must be canonicalized and scrubbed; FIRMS-style path credentials require path redaction too.

Before publication: inspect `git diff --cached`, run repository checks and an approved secret scanner, inspect tracked filenames, review licensing, and confirm no raw data or private logs. A regex scan is only a basic check, not certification. If a secret is exposed, revoke/rotate it first, stop affected access, determine exposure, and then clean repository history through a separately reviewed procedure. Deleting a file does not revoke a key.

## Identity and authorization

Use authenticated identity from verified token signature, issuer, audience, expiry, and required session state. Do not derive authorization from user-editable profile metadata. Users, organizations, and membership roles are relational records. Future Supabase Auth maps verified subject IDs to `app.app_user.external_subject`; it is not a dependency of the initial SQL.

The initial private `app` schema is not exposed through a browser Data API. All tables have enabled and forced RLS, and public privileges are revoked. No read/write policies or app-role grants are shipped: this intentionally denies application access until a role-specific migration and adversarial tests exist. A server using the table owner, superuser, or service-role bypass would defeat this boundary and is forbidden for normal requests. See [database security design](DATABASE.md#authorization-and-rls).

Future runtime policies must verify membership from the database, deny disabled members, distinguish owner/admin/analyst/viewer, and preserve organization identity on updates. Object authorization mirrors database row authorization. Signed object links must be short-lived and never reused as public citations. Revocation and stale JWT behavior must be tested before pilot release.

## Tools, network, and files

The model may select only registered read/analysis tools. Parameters pass strict schema, region/date/size, source coverage, and capability checks. The tool runtime cannot run arbitrary SQL or shell commands. URLs come from reviewed source configurations; user-provided URLs are not accepted as fetch destinations. Enforce TLS, redirect host checks, DNS/IP controls against private-network access, timeouts, response limits, and redaction. Source documents and model outputs are untrusted inputs.

Workers decode files in isolation with CPU/memory/disk/time quotas. Verify magic bytes and declared formats, reject path traversal and archive bombs, pin dependencies, and scan changes for vulnerable parsers. No arbitrary code embedded in notebooks, pickles, or model repositories may execute. Review any model remote-code requirement explicitly.

## Privacy and retention

Collect the coarsest region needed. Browser location and camera access require affirmative consent; neither is required for basic chat. Default application logs contain IDs/statuses rather than messages, images, coordinates, or tokens. Restrict detailed failure artifacts and expire them. Provider privacy, retention, residency, and training-use terms are release gates, not assumptions.

Proposed defaults, to be approved before collecting user data: conversations and tool argument payloads 30 days; general operational logs 14 days; access/audit metadata 90 days; reproducibility manifests and licensed public scientific assets for the published analysis lifetime. Users can delete private content earlier. Record redacted tombstones rather than immutable personal payloads. Legal/contractual requirements may change these defaults and must be documented.

Backups have explicit expiry and deletion propagation; access controls apply equally to backups. Immutable scientific provenance excludes personal content. A privileged maintenance process can perform authorized retention deletion with an audit event; trigger protections are not a substitute for policy or a permanent ban on privacy deletion.

## Science and scope safeguards

Every numerical claim requires source/version/time/unit/QA context. A model cannot invent measurements to complete a map. No targeting, harm/impact forecasting, dispatch, sensor tasking, or autonomous control tools are provided. Space Life Science handles only benign equipment telemetry after a suitable dataset is approved. Human biometrics, medical interpretation, biological experimentation, and private crew data are outside scope.

## Release checks and incident handling

Required checks: cross-tenant read/write tests including indirect joins and object links; anonymous/expired/revoked identity tests; membership-change tests; no role elevation via client metadata; safe update predicates; source prompt-injection tests; credential redaction; parser resource limits; pinned dependency/license review; tested restore; and cost cap enforcement. Current schema checks cover deny-by-default structure, not completed application authorization.

On an incident: disable the affected tool/credential, preserve minimized audit evidence, isolate affected data, assess scientific outputs and tenant exposure, invalidate cached answers if integrity is affected, communicate through an approved private channel, and document recovery and prevention. A public issue should contain no exploit secrets or personal information. A reporting contact must be configured before public service launch; no personal address is embedded here.

Authoritative implementation references: [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security), [API security](https://supabase.com/docs/guides/api/securing-your-api), and [PostgreSQL row security](https://www.postgresql.org/docs/current/ddl-rowsecurity.html). Revalidate these before enabling client access.
