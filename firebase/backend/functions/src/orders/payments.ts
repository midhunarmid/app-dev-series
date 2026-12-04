import { db, ignoreAlreadyExists, now } from "../common";

/**
 * A fake payment provider that behaves like a real one: refunds take an
 * idempotency key, and a repeated key is a no-op. Swap in your provider's SDK.
 */
export function payments(apiKey: string) {
  return {
    async refund(paymentId: string, opts: { idempotencyKey: string }) {
      await db().collection("_payments").doc(opts.idempotencyKey)
        .create({ paymentId, keyLength: apiKey.length, at: now() })
        .catch(ignoreAlreadyExists);
    },
  };
}