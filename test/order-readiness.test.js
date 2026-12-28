import test from "node:test";
import assert from "node:assert/strict";
import { evaluateOrderReadiness } from "../src/core/order-readiness.js";

const readyInput = {
  productVerified: true,
  supplierVerified: true,
  stockVerified: true,
  fulfilmentVerified: true,
  legalChecksPassed: true,
  customerAuthorized: true,
  availableFundsMinor: 25000,
  requiredFundsMinor: 18000,
  availableRefundReserveMinor: 5000,
  requiredRefundReserveMinor: 3000,
};

test("allows readiness only when every required condition is satisfied", () => {
  assert.deepEqual(evaluateOrderReadiness(readyInput), { eligible: true, reasons: [] });
});

test("blocks if stock is not verified", () => {
  const result = evaluateOrderReadiness({ ...readyInput, stockVerified: false });
  assert.equal(result.eligible, false);
  assert.ok(result.reasons.includes("STOCKVERIFIED_NOT_CONFIRMED"));
});

test("blocks if cleared funds are insufficient", () => {
  const result = evaluateOrderReadiness({ ...readyInput, availableFundsMinor: 1000 });
  assert.equal(result.eligible, false);
  assert.ok(result.reasons.includes("INSUFFICIENT_AVAILABLE_FUNDS"));
});

test("blocks if refund reserve is insufficient", () => {
  const result = evaluateOrderReadiness({ ...readyInput, availableRefundReserveMinor: 0 });
  assert.equal(result.eligible, false);
  assert.ok(result.reasons.includes("INSUFFICIENT_REFUND_RESERVE"));
});

test("rejects invalid monetary values", () => {
  const result = evaluateOrderReadiness({ ...readyInput, availableFundsMinor: 1.5 });
  assert.equal(result.eligible, false);
  assert.ok(result.reasons.some((reason) => reason.startsWith("INVALID_")));
});

test("does not treat missing input as eligible", () => {
  assert.deepEqual(evaluateOrderReadiness(null), { eligible: false, reasons: ["INVALID_INPUT"] });
});
