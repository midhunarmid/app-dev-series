import { FieldValue } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { db, isEmulator, now, parseOrThrow, requireUid } from "../common";
import { PlaceOrderInput } from "./schemas";

/**
 * Checkout on the server (sessions 36, 38 and 42): real prices, real stock,
 * an idempotent client-made order ID, and App Check with single-use tokens.
 * The emulators don't issue App Check tokens, so enforcement is off there.
 */
export const placeOrder = onCall(
  { enforceAppCheck: !isEmulator, consumeAppCheckToken: !isEmulator },
  async (req) => {
    const uid = requireUid(req.auth);
    const { orderId, items } = parseOrThrow(PlaceOrderInput, req.data);
    const ref = db().collection("orders").doc(orderId);

    return db().runTransaction(async (tx) => {
      const existing = await tx.get(ref);
      if (existing.exists) {
        if (existing.get("ownerId") !== uid) {
          throw new HttpsError("already-exists", "Order ID in use.");
        }
        return { orderId, status: existing.get("status") }; // a retried call
      }

      const productRefs = items.map((i) => db().collection("products").doc(i.productId));
      const products = await tx.getAll(...productRefs);
      let totalMinor = 0;
      const lines = products.map((p, idx) => {
        const item = items[idx];
        const data = p.data();
        if (!data || data.active === false) {
          throw new HttpsError("not-found", `No product ${item.productId}.`);
        }
        if ((data.stock ?? 0) < item.qty) {
          throw new HttpsError("failed-precondition", `Out of stock: ${data.name}.`);
        }
        totalMinor += data.priceMinor * item.qty;
        return { productId: p.id, name: data.name, qty: item.qty, priceMinor: data.priceMinor };
      });

      products.forEach((p, idx) =>
        tx.update(p.ref, { stock: FieldValue.increment(-items[idx].qty) }));
      tx.create(ref, {
        ownerId: uid,
        number: `A-${orderId.slice(-6).toUpperCase()}`,
        status: "placed",
        items: lines,
        itemCount: lines.length,
        totalMinor,
        currency: "EUR",
        createdAt: now(),
      });
      return { orderId, status: "placed" };
    });
  });