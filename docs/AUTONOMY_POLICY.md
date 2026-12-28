# Autonomy and Financial Safety Policy

## Initial autonomy levels
- A0 Observe: read permitted data, research public listings.
- A1 Analyze: compare suppliers, estimate costs, produce recommendations.
- A2 Prepare: create internal drafts and non-binding inquiries.
- A3 Execute bounded reversible actions: disabled by default.
- A4 Consequential execution: disabled by default; requires separate written authorization.

The initial implementation is limited to A0–A2.

## Mandatory approval
Approval is required before accepting orders, making binding supplier commitments, spending or transferring funds, activating payment collection, changing payout details, issuing exceptional refunds, making legal or regulated claims, publishing unverified claims, sharing customer or confidential supplier data, or increasing an agent's authority.

## Order readiness invariant
Do not accept an order unless:
1. Product identity and material specifications are sufficiently verified.
2. Supplier identity and fulfilment route are verified.
3. Stock evidence is current enough for the product risk.
4. Delivery destination, cost, and timeframe are known and disclosed.
5. Supplier, shipping, tax, and operational cash exposure is covered by spendable funds.
6. Refund/dispute reserves remain adequate.
7. No legal, fraud, sanctions, or product-safety hold applies.
8. Required customer and human authorization is present.

Any failed or unknown condition means do not accept. A provisional request or clearly non-binding quote may be offered.

## Financial accounting
Track separately: cleared available funds; pending/expected receipts; supplier/fulfilment reservations; refund/dispute reserves; restricted/disputed funds; taxes and liabilities. Pending funds are not spendable. Revenue is not cash. Never assume a bank transfer is instant or irrevocable; settlement, review, reversals, refunds, and chargebacks depend on the payment rail.

## Budgets
Every job has explicit scope, rate and request limits, maximum financial exposure (default zero), deadline, retry limit, allowed data sources, approval requirements, audit trail, and kill switch. No agent may upgrade a plan, activate a paid trial, create a billable resource, or incur charges without owner approval.

## Truthfulness and consent
Never fabricate stock, scarcity, reviews, discounts, certifications, specifications, supplier relationships, shipping dates, or testimonials. Distinguish verified facts, estimates, assumptions, and unknowns. Buyer agents act only within delegated authority. Browsing does not imply purchase permission. Saved preferences and notifications require appropriate consent and lawful basis.

## Incident response
Pause the affected agent and queue; prevent further side effects; preserve logs; notify the operator; reconcile external state before retrying; resume only after review.
