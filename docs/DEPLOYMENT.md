# Deployment and Cost Constraints

## Current state
No domain, hosting provider, ACP database project, payment provider, or production secrets are configured. Initial checks need only GitHub Actions and Node.js.

## Provider selection criteria
Check whether a card is required; free-tier availability; automatic upgrade/overage behavior; sleep and cold-start rules; build, bandwidth, storage, database and execution quotas; export/portability; region/privacy/security; commercial-use terms. Date-stamp every cost/limit review. Do not call a service permanently free based on a marketing page.

## Stages
1. Repository-only: docs, pure rules, tests, CI. No external credentials.
2. Preview: non-production UI only after a no-card host and its limits are reviewed.
3. Private data: create a dedicated ACP database project; never reuse unrelated project credentials or schemas.
4. Public catalogue: expose reviewed public fields through a controlled API.
5. Live commerce: blocked until legal, supplier, finance, fulfilment, payment, and operational approvals.

## Secrets
Use environment variables locally and the selected host's secret manager in production. Never commit service-role keys, passwords, API keys, OAuth tokens, or browser session files.

## Recovery
Tie deployments to commits. Review migrations and backup/restore before schema changes. Rolling back code does not undo supplier orders, payments, refunds, or messages; reconcile external state.

## Cost guardrail
ACP must not autonomously create paid resources, upgrade plans, activate trials, or incur usage charges. If billing behavior is unclear, the provider is unsuitable until verified.
