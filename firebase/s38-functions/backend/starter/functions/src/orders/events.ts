import { onDocumentUpdated } from "firebase-functions/v2/firestore";

/**
 * Session 38 exercise: one status event per status change.
 *
 * TODO:
 *  1. Return early unless before.status !== after.status.
 *  2. Write orders/{orderId}/events/{event.id} with { status, ownerId, at: now() }.
 *     Using event.id as the document ID makes running twice harmless.
 * (Session 39 adds the "shipped" push notification here.)
 */
export const onOrderStatusChange = onDocumentUpdated("orders/{orderId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;
  // TODO
});
