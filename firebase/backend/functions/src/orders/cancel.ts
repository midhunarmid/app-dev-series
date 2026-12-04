import { HttpsError, onCall } from "firebase-functions/v2/https";
import { SHIPPED, db, now, parseOrThrow, requireUid } from "../common";
import { CancelInput } from "./schemas";

/** Cancel an order, if it hasn't shipped (the 409 from session 15, now on the server). */
export const cancelOrder = onCall(async (req) => {
  const uid = requireUid(req.auth);
  const { orderId } = parseOrThrow(CancelInput, req.data);
  const ref = db().collection("orders").doc(orderId);

  return db().runTransaction(async (tx) => {
    const order = (await tx.get(ref)).data();
    if (!order || order.ownerId !== uid) {
      throw new HttpsError("not-found", "No such order.");
    }
    if (order.status === "cancelled") return { status: "cancelled" }; // twice is fine
    if (SHIPPED.includes(order.status)) {
      throw new HttpsError("failed-precondition", "Already shipped.");
    }
    tx.update(ref, { status: "cancelled", updatedAt: now() });
    return { status: "cancelled" };
  });
});