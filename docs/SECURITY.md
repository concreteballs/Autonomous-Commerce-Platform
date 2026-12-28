# Security Model

## Objectives
Protect customer and supplier data, prevent unauthorized commerce actions, constrain agent authority, and make external side effects traceable.

## Baseline controls
- Deny by default; grant minimum permissions.
- Keep secrets, API keys, cookies, database URLs, and payment credentials out of Git.
- Never expose Supabase service-role or secret keys to browser/mobile clients.
- Authorize every protected resource and action on the server.
- Enforce tenant-scoped access; authentication alone is not authorization.
- Enable RLS on every table in an exposed Supabase schema.
- Keep privileged queue, finance, and audit operations server-side.
- Validate schemas, payload sizes, URLs, quantities, and enums.
- Rate-limit public APIs and detect abuse.
- Sign and timestamp webhooks; verify signatures and prevent replay.
- Use idempotency keys for external mutations.
- Redact credentials and unnecessary personal/financial data from logs.
- Define retention and deletion before collecting customer histories.
- Record privileged actions and approval decisions in an append-only audit trail.

## Trust boundaries
1. Browser and external agents are untrusted inputs.
2. API authenticates, validates, authorizes, and scopes requests.
3. Workers receive only job-scoped authority.
4. Database is canonical; privileged access stays server-side.
5. Supplier/provider responses are untrusted until validated.
6. Model output is a suggestion, never executable authority; deterministic policy checks every tool action.

## Customer and supplier data
Do not expose another customer's order, address, or request. Do not reveal private supplier contacts, negotiated terms, cost basis, margins, or internal risk notes through public catalogue APIs. Share only necessary fields. Minimize personal data.

## Supabase controls
RLS and table grants are separate controls. Current Supabase projects no longer automatically expose new public tables through the Data API by default; explicitly review grants and API exposure. Do not use editable user metadata for authorization. Avoid SECURITY DEFINER unless a reviewed requirement demands it. Keep service-role credentials server-only.

## Required production tests
Cross-tenant and IDOR; anonymous access and RLS; agent scope escalation; unsigned/replayed webhooks; duplicate-event idempotency; rate limits; secret scanning; dependency checks; order/finance boundaries; audit completeness.

## Incident controls
Every worker and agent must be pausable. Operators need a way to disable external writes without disabling read-only inspection.
