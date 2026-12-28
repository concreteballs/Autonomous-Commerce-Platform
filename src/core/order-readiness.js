/**
 * Deterministic guard for a future order-acceptance workflow.
 * This module does not accept orders or move money.
 */
export function evaluateOrderReadiness(input) {
  const reasons = [];
  if (!input || typeof input !== "object") {
    return { eligible: false, reasons: ["INVALID_INPUT"] };
  }

  for (const key of [
    "productVerified",
    "supplierVerified",
    "stockVerified",
    "fulfilmentVerified",
    "legalChecksPassed",
    "customerAuthorized",
  ]) {
    if (input[key] !== true) reasons.push(key.toUpperCase() + "_NOT_CONFIRMED");
  }

  const values = {
    availableFundsMinor: input.availableFundsMinor,
    requiredFundsMinor: input.requiredFundsMinor,
    availableRefundReserveMinor: input.availableRefundReserveMinor,
    requiredRefundReserveMinor: input.requiredRefundReserveMinor,
  };

  for (const [name, value] of Object.entries(values)) {
    if (!Number.isSafeInteger(value) || value < 0) {
      reasons.push("INVALID_" + name.replace(/[A-Z]/g, (letter) => "_" + letter).toUpperCase());
    }
  }

  if (Number.isSafeInteger(values.availableFundsMinor) &&
      Number.isSafeInteger(values.requiredFundsMinor) &&
      values.availableFundsMinor >= 0 && values.requiredFundsMinor >= 0 &&
      values.availableFundsMinor < values.requiredFundsMinor) {
    reasons.push("INSUFFICIENT_AVAILABLE_FUNDS");
  }

  if (Number.isSafeInteger(values.availableRefundReserveMinor) &&
      Number.isSafeInteger(values.requiredRefundReserveMinor) &&
      values.availableRefundReserveMinor >= 0 && values.requiredRefundReserveMinor >= 0 &&
      values.availableRefundReserveMinor < values.requiredRefundReserveMinor) {
    reasons.push("INSUFFICIENT_REFUND_RESERVE");
  }

  return { eligible: reasons.length === 0, reasons };
}
