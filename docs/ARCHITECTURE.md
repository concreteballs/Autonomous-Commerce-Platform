# Architecture

## System shape
ACP starts as a modular monolith with clear package boundaries and separately runnable workers. This avoids premature microservices while preserving future separation.

Logical flow:
- Human buyers, external buyer agents, and operators enter through the storefront or API edge.
- Authentication and policy checks authorize each request.
- Commerce core coordinates Product Intelligence, Supplier Intelligence, Offers/Agent Commerce, Orders, and Finance Controls.
- Domain events enqueue durable jobs.
- Background workers call provider adapters.
- PostgreSQL stores canonical transactional state and audit history.

## Components
- Web application: storefront, buyer-agent UI, operator console, versioned APIs.
- Application core: domain services, validation, authorization, pricing rules, orchestration.
- Worker: asynchronous discovery, supplier checks, offer preparation, notifications, reconciliation.
- Database: products, offers, requests, orders (later), job state, audit history.
- Adapters: model providers, supplier sources, shipping, payments, feeds, external commerce protocols.

## Domain boundaries
| Module | Responsibility | Boundary |
|---|---|---|
| Product Intelligence | Normalize product facts, evidence, demand, opportunity scores | Estimates are not verified facts |
| Supplier Intelligence | Verify supplier identity, stock evidence, terms, reliability | No unapproved commitments |
| Landing Page Intelligence | Evaluate design patterns and conversion evidence | Do not copy protected creative work |
| Storefront Engine | Build, validate, publish pages | No unsupported claims |
| SEO/GEO | Metadata, feeds, structured data | No ranking guarantees |
| Agent Commerce | Structured requests and offers | No private data leakage |
| Buyer Agent | Search, compare, explain | No purchase without authority |
| Order Manager | Order state and fulfilment | No unverified or unfunded acceptance |
| Finance Controls | Funds, obligations, reserves, reconciliation | Pending funds are not spendable |
| Marketing Intelligence | Channel analysis and campaigns | No spam or unauthorized publishing |
| Analytics | Funnel, margin, reliability, incidents | Do not rewrite financial source records |

## Canonical data
PostgreSQL is the source of truth. Search indexes, caches, generated pages, and analytics aggregates are derived and rebuildable. Important external facts carry source, observation time, verification state, confidence, and expiry/recheck policy.

## One-domain routing
Planned routes: /, /products/{slug}, /categories/{slug}, /collections/{slug}, /request, /agent, /agent/api/v1/*.
The domain is not selected. Canonical URLs must be configurable.

## Integrations
Use adapters and versioned contracts. Do not bind the core to one model provider, marketplace, payment processor, or agent protocol. Candidate integrations include REST, MCP, product feeds, and evolving commerce protocols. Compatibility is tested per integration; protocol support does not guarantee discovery.

## Reliability
All async work is durable and idempotent. Retries are bounded. Consequential actions create audit events. Human approval is a first-class state. Every autonomous subsystem has a pause switch and bounded permissions.

## Technology baseline
Repository checks use Node.js 22 and built-in tooling. Production framework, hosting, and database project remain open pending a no-card/free-tier review and deployment proof. Supabase is a candidate, not yet assigned to ACP.
