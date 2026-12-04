import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { db, now } from "../common";
import { notifyShipped, type OrderData } from "./notify";

/** One status event per status change (session 38), and a push when it ships (session 39). */
export const onOrderStatusChange = onDocumentUpdated("orders/{orderId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data() as OrderData | undefined;
  if (!before || !after || before.status === after.status) return; // not a status change

  await event.data!.after.ref
    .collection("events").doc(event.id) // run twice: same document, harmless
    .set({ status: after.status, ownerId: after.ownerId, at: now() });

  if (after.status !== "shipped") return;
  const user = await db().collection("users").doc(after.ownerId).get();
  if (user.get("shippingAlerts") === false) return; // their choice, on every device
  await notifyShipped(event.params.orderId, after);
});