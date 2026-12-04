import { getMessaging, type BatchResponse, type MulticastMessage } from "firebase-admin/messaging";
import { db, isEmulator, now } from "../common";

export interface OrderData { ownerId: string; number: string; status: string }

/** The one call we need from FCM, behind an interface so tests can fake it. */
export interface Sender {
  sendEachForMulticast(message: MulticastMessage): Promise<BatchResponse>;
}

/** There's no FCM emulator, so locally we record what would have been sent. */
const recordingSender: Sender = {
  async sendEachForMulticast(message) {
    await db().collection("_sent").add({ ...message, at: now() });
    return {
      successCount: message.tokens.length,
      failureCount: 0,
      responses: message.tokens.map(() => ({ success: true, messageId: "emulated" })),
    };
  },
};

export const sender = (): Sender => (isEmulator ? recordingSender : getMessaging());

export async function tokensOf(uid: string): Promise<string[]> {
  const snap = await db().collection(`users/${uid}/tokens`).get();
  return snap.docs.map((d) => d.id);
}

export async function notifyShipped(orderId: string, order: OrderData): Promise<void> {
  const tokens = await tokensOf(order.ownerId);
  if (tokens.length === 0) return;

  const res = await sender().sendEachForMulticast({
    tokens,
    notification: { title: `Order ${order.number} has shipped`, body: "Tap to track it." },
    data: { link: `https://shop.example.com/orders/${orderId}` },
    android: { collapseKey: orderId, notification: { channelId: "orders", tag: orderId } },
  });
  await pruneInvalid(order.ownerId, tokens, res);
}

const GONE = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

async function pruneInvalid(uid: string, tokens: string[], res: BatchResponse) {
  const writer = db().bulkWriter();
  res.responses.forEach((r, i) => {
    if (r.error && GONE.has(r.error.code)) {
      writer.delete(db().doc(`users/${uid}/tokens/${tokens[i]}`));
    }
  });
  await writer.close();
}