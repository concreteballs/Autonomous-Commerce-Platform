# Background Jobs

## Purpose
Product research, supplier checks, quote requests, page generation, notifications, and reconciliation may exceed an HTTP request lifetime. Validate and enqueue work, then return a job/request ID.

## Job record
Include job ID, tenant ID, type, schema version, validated payload without secrets, state, attempt count, maximum attempts, run_after, lease owner/token/expiry, idempotency key, redacted error, and lifecycle timestamps.

States: queued, leased, retry_wait, succeeded, dead, cancelled.

## Worker lifecycle
1. Select eligible queued/retry jobs.
2. Claim atomically with a lease.
3. Validate job type, payload, tenant, and policy.
4. Execute within timeout and resource limits.
5. Persist result and audit event.
6. Retry transient errors with bounded exponential backoff and jitter.
7. Move permanent/exhausted jobs to dead and alert an operator.
8. Reclaim expired leases safely.

## Idempotency
Scope keys by tenant and operation. Replays return the previous result. Cover external side effects too: supplier orders, payments, refunds, webhooks, notifications. Provider idempotency and reconciliation are needed if a provider succeeded but the worker crashed before recording success.

## Event envelope
{
  "event_id": "uuid",
  "event_type": "offer_request.created",
  "schema_version": 1,
  "tenant_id": "uuid",
  "occurred_at": "ISO-8601",
  "correlation_id": "uuid",
  "causation_id": null,
  "data": {}
}

Events are facts, not commands. Consumers validate versions and deduplicate by event ID.

## Operations
Bound concurrency per tenant/provider. Set deadlines and payload limits. Provide retry caps, dead-letter handling, pause/resume, kill switch, queue metrics, and redacted logs. Model output cannot bypass deterministic policy.

## Initial choice
Start with a PostgreSQL-backed queue design to minimize infrastructure. Do not enable a paid queue/worker product before throughput and free-tier limits are measured.
