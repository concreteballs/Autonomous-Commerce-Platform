# Initial Data Model

The SQL in supabase/schema.sql is a draft and is not deployed.

## Tenancy
- tenants: merchant/workspace boundary.
- tenant_memberships: authenticated users and roles.
Buyer identities remain separate from operator membership.

## Product and sourcing
- products: normalized catalogue item, slug, lifecycle, public-safe attributes, evidence.
- supplier_offers: supplier-specific price, currency, availability evidence, shipping terms, verification, observation time.
Private sourcing fields must never appear in public product responses.

## Buyer requests
- offer_requests: requester type/reference, requested item, quantity, destination country, constraints, state, expiry.
Minimize request data. Do not store raw agent bearer tokens in request records.

## Operations
- jobs: durable work, state, attempts, scheduling, lease, idempotency.
- audit_events: actor, action, resource, decision, approval, timestamp, redacted context.
Orders, payment_events, financial_reservations, and shipments require a separate reviewed schema before live commerce.

## Common rules
- UUID primary keys and UTC timestamptz timestamps.
- Money in integer minor units or exact numeric, never floating point.
- Currency as ISO 4217 code.
- External facts include source and observation time.
- Explicit statuses and validated transitions.
- RLS on every exposed-schema table.
- No secrets in JSON fields or audit payloads.
