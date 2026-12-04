import { getStorage } from "firebase-admin/storage";
import { logger } from "firebase-functions";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { db } from "../common";

/** Nightly: delete photos that no order links to (session 37's orphans). */
export const sweepOrphanPhotos = onSchedule(
  { schedule: "every day 03:00", timeZone: "Europe/London" },
  async () => {
    const [files] = await getStorage().bucket().getFiles({ prefix: "users/" });
    const dayAgo = Date.now() - 24 * 60 * 60 * 1000;

    for (const file of files) {
      const created = Date.parse(file.metadata.timeCreated ?? "");
      if (Number.isNaN(created) || created > dayAgo) continue; // may still be linking
      const orderId = file.name.split("/")[3];
      if (!orderId) continue;
      const order = await db().collection("orders").doc(orderId).get();
      const linked = (order.get("photoPaths") ?? []) as string[];
      if (linked.includes(file.name)) continue;
      await file.delete();
      logger.info("deleted orphan", { path: file.name });
    }
  });