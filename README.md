# Autonomous Commerce Platform

An agent-native commerce platform for product discovery, supplier validation, storefront publishing, human and agent buyers, and controlled commerce operations.

## Status
Block 1 — Foundation and architecture. No live storefront, payment processing, supplier commitments, or autonomous purchasing is enabled.

## Documents
- ROADMAP.md — 12-block delivery plan
- docs/ARCHITECTURE.md — system boundaries and modules
- docs/AUTONOMY_POLICY.md — autonomy levels and financial safety
- docs/SECURITY.md — trust boundaries and controls
- docs/DATA_MODEL.md — initial domain model
- docs/API_CONTRACTS.md — planned public and agent interfaces
- docs/JOBS.md — durable background work
- docs/DEPLOYMENT.md — no-card and cost constraints
- supabase/schema.sql — un-applied database schema draft

## Principles
- One primary domain; no Shopify dependency.
- No mandatory paid services or card-backed trials at the start.
- No order acceptance without verified fulfilment and adequate cleared funds.
- Payment integration deferred until separately authorized.
- Human approval for consequential actions.
- Provider-agnostic integrations, least privilege, auditability, idempotency.

## Local checks
Requirements: Node.js 22+ and npm.
Run: npm ci, npm run check, npm test.

The initial checks use Node's built-in test runner and have no third-party runtime dependencies. No credentials, payment card, or hosted database are required.

## Limitations
This is a foundation, not a production commerce system. SQL is a draft and has not been applied to any Supabase project. Hosting, domain, payments, suppliers, and production credentials are not configured.
