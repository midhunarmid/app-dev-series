import { HttpsError, onCall } from "firebase-functions/v2/https";
import { parseOrThrow, requireUid } from "../common";
import { CancelInput } from "./schemas";

/**
 * Session 38 exercise: cancel an order, if it hasn't shipped.
 *
 * TODO:
 *  1. In a transaction, read orders/{orderId}.
 *  2. Missing, or not owned by uid? throw HttpsError("not-found", ...).
 *  3. Already cancelled? Return { status: "cancelled" } (calling twice is fine).
 *  4. Shipped or delivered? throw HttpsError("failed-precondition", "Already shipped.").
 *  5. Otherwise update { status: "cancelled", updatedAt: now() }.
 * Tests: tests/functions.test.ts ("cancelOrder"). Solution: firebase/backend.
 */
export const cancelOrder = onCall(async (req) => {
  const uid = requireUid(req.auth);
  const { orderId } = parseOrThrow(CancelInput, req.data);
  throw new HttpsError("unimplemented", `TODO: cancel ${orderId} for ${uid}`);
});
