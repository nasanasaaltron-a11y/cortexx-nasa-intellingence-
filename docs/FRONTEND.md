# Frontend and interaction specification

## Information architecture

One conversation is the primary workspace. Desktop uses a conversation column and a map/chart work area with an evidence drawer. Small screens use accessible tabs for conversation, map, chart, and evidence while preserving the same selected region/time. The interface must be useful without a map, GPU, location permission, camera, or continuous connectivity.

React and TypeScript are the planned web stack, with a future Vercel deployment after backend validation. No frontend framework/package has been installed. Select and pin actual dependencies during the environment-to-implementation gate. MapLibre GL JS is the 2D map candidate; evaluate attribution, tile license, bundle size, accessibility fallback, and browser support before adoption.

## Main components

| Component | Required behavior |
| --- | --- |
| Conversation list and search | Tenant-filtered history, title/date/status, deletion state; no message content in analytics |
| Composer | Region and date chips, variable suggestions, unit/time context, submit/cancel; no silent geolocation |
| Answer card | Supported/partial/abstained status, plain-language explanation, linked numeric claims and limitations |
| Map | 2D points/grid footprints/polygons, source attribution, scale/legend, time and resolution labels |
| Chart/table | Units on axes, null gaps, provisional markers, observed sample counts; downloadable accessible table |
| Evidence drawer | Product/version, retrieval and observation times, QA, method, original-source link and authorized manifest |
| Source search | Reviewed capabilities, coverage, units, access/validation state; disabled sources explain blockers |
| Admin area | Organization members/roles, usage, job status/cancellation, retention, source health; never show secret values |

## Interaction states

The client distinguishes idle, validating, queued, fetching, calculating, composing, complete, partial, cancelled, and failed. These reflect server events, not an animated fiction. Stream progress and answer content through the API contract. Event sequence numbers permit reconnection without duplicate tokens or tools. Keep a stable request ID and show whether reconnection succeeded.

Cancellation sends a server cancellation request and disables new calls immediately; a running external call may finish before its timeout. Label it “cancellation requested” until acknowledged. Retain authorized completed evidence as partial, never imply all work was undone. Retry uses idempotency and explicit request context; do not charge twice for a reconnect.

Missing data shows a gap and reason. Stale data shows source age and retrieval age separately. A source outage offers the last permitted cached result only with its timestamp and stale state. Empty search results differ from denied access and unavailable search. Source QA failure blocks a green success treatment. Schema errors show a safe user message and trace ID without raw credentials or stack traces.

## Honest maps and camera behavior

2D remains the default. Zooming into a coarse product retains its cell footprint and support label. No smoothing creates the impression of new measurements. Surface, air, and water temperatures have different legends and definitions. Antimeridian and polar products require validated projection handling; unsupported overlays are withheld.

3D is opt-in only when real, validated, licensed elevation tiles are available. Label DSM versus bare-earth terrain, acquisition epoch, vertical datum, resolution, source, and exaggeration. Missing terrain remains missing. Disable 3D on unsupported devices and preserve 2D/table access. A decorative globe is never evidence of actual topography. See [architecture terrain gate](ARCHITECTURE.md#interface-2d-first-real-3d-only).

Camera uploads are later, optional, consented inputs for description unless calibration and validation support a dedicated measurement tool. Strip unnecessary EXIF. Do not infer exact location, temperature, pollution, or biological conclusions from a casual image.

## Design system and accessibility

Use semantic tokens for text, background, border, focus, spacing, typography, status, and chart series. Reserve status colors for meaning and pair them with text/icons. Units and caveats must remain readable at narrow widths; no tiny decorative scientific labels. Respect reduced motion and contrast settings; never use color alone for QA or values.

Target WCAG 2.2 AA. Provide visible focus, skip links, properly labeled controls, keyboard map alternatives, adequate targets, zoom/reflow support, and screen-reader announcements that summarize streaming updates without reading every token. Tables must expose headers and caption/context. Test keyboard-only and screen-reader primary journeys in addition to automated checks. Validate mobile portrait, tablet, desktop, high zoom, slow network, and WebGL-unavailable states.

## Admin boundaries and verification

Organization owners administer their own organization; global source admission is a separate permission. Member-role and retention changes show concrete effects and require server authorization. Operational panels show safe aggregated metrics, queue failures, source validation status, and budget remaining. A “configured” provider means configuration exists, not that its credential has been exposed or its scientific output validated.

Frontend tests must use typed API fixtures labeled as fixtures, not live measurements. End-to-end gates cover a real authorized answer, partial source result, cancellation, reconnect, citation navigation, cross-tenant denial, and accessible export. Validate actual backend integration before Vercel deployment; do not present a static mock as a working product.
