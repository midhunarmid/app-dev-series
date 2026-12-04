import { defineSecret } from "firebase-functions/params";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { db, ignoreAlreadyExists, now } from "../common";
import { payments } from "./payments";

export const paymentsKey = defineSecret("PAYMENTS_API_KEY");

/** One refund and one email, however often this runs (session 38's warm-up). */
export const refundOnCancel = onDocumentUpdated(
  { document: "orders/{orderId}", retry: true, secrets: [paymentsKey] },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (after?.status !== "cancelled") return;
    if (before?.status === "cancelled") return;

    const key = `refund-${event.params.orderId}`; // same key on every run
    await payments(paymentsKey.value())
      .refund(after.paymentId ?? "demo-payment", { idempotencyKey: key });

    await db().collection("mail").doc(key)
      .create({
        to: after.ownerId,
        template: "refund",
        orderNumber: after.number,
        at: now(),
      })
      .catch(ignoreAlreadyExists); // create() is the lock: one email, ever
  });