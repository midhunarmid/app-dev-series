import { z } from "zod";

export const CancelInput = z.object({
  orderId: z.string().min(1).max(64),
  reason: z.enum(["changed_mind", "too_slow", "other"]).optional(),
});

// IDs and quantities only. Prices come from the server's own data.
export const PlaceOrderInput = z.object({
  orderId: z.string().min(8).max(64), // made by the app, so retries are safe
  items: z.array(z.object({
    productId: z.string().min(1).max(64),
    qty: z.number().int().min(1).max(20),
  })).min(1).max(50),
});