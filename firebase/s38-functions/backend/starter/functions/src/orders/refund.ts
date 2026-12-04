import { defineSecret } from "firebase-functions/params";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";

export const paymentsKey = defineSecret("PAYMENTS_API_KEY");

/**
 * Session 38 exercise (the warm-up): one refund and one email, however often this runs.
 *
 * TODO:
 *  1. Only when the status becomes "cancelled" (and wasn't already).
 *  2. key = `refund-${orderId}`: the same on every run.
 *  3. payments(paymentsKey.value()).refund(paymentId, { idempotencyKey: key })
 *  4. db().collection("mail").doc(key).create({...}).catch(ignoreAlreadyExists)
 */
export const refundOnCancel = onDocumentUpdated(
  { document: "orders/{orderId}", retry: true, secrets: [paymentsKey] },
  async (event) => {
    // TODO
    void event;
  });
