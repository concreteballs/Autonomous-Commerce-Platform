# API and Agent Contracts

## Principles
Version public endpoints under /api/v1 or /agent/api/v1. Use UTF-8 JSON, strict validation, authentication for private operations, scoped agent credentials, idempotency keys for mutations, request IDs for async work, and minimum disclosure. Never expose private supplier records, margins, credentials, or another buyer's data.

## Planned catalogue interface
GET /agent/api/v1/products
Query: q, category, page, page_size, attribute filters.
Response: public-safe identifiers, names, descriptions, specifications, verified price/availability only, currency, delivery/returns summary, canonical URL, freshness metadata.

GET /agent/api/v1/products/{product_id}
Returns public-safe product detail only.

## Planned offer request
POST /agent/api/v1/offer-requests

Example body:
{
  "product_id": "uuid-or-null",
  "query": "item or specification",
  "quantity": 2,
  "destination": {"country": "ES"},
  "constraints": {"max_total_minor": 50000, "currency": "EUR"},
  "response_mode": "poll"
}

This is illustrative, not a production schema. Validate all fields and avoid collecting full addresses unless needed. Response includes request_id, status, created_at, and polling URL. It is not a quote or order confirmation.

GET /agent/api/v1/offer-requests/{request_id}
Returns status and approved offer only to the request owner or authorized agent. Callbacks require signed payloads and replay protection.

## Offer lifecycle
received → validating → researching → awaiting_supplier → offer_ready | needs_human_review | rejected | expired

Every offer states whether indicative or binding, expiry, quantity, currency, total price, delivery estimate, assumptions, exclusions, and verification state. Initial offers are non-binding.

## Errors
Return stable error codes and a request ID. Do not leak stack traces, supplier data, or authorization details.

## Agent authentication
Use individually revocable credentials with explicit scopes, expiry, rate limits, and audit identity. Store only one-way hashes of long-lived API secrets. Prefer short-lived tokens. Catalogue access does not imply purchase permission.

## Compatibility
External protocol adapters map to internal contracts. Protocol-specific fields stay in adapters and cannot weaken authorization or safety.
