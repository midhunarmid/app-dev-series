import { getStorage } from "firebase-admin/storage";
import * as v1 from "firebase-functions/v1";
import { db } from "../common";

/** Account deletion (sessions 33 and 38): delete their data, anonymise their orders. */
export const cleanUpDeletedUser = v1.region("europe-west1").auth.user().onDelete(async (user) => {
  const writer = db().bulkWriter();
  await db().recursiveDelete(db().doc(`users/${user.uid}`), writer);

  const orders = await db().collection("orders").where("ownerId", "==", user.uid).get();
  for (const o of orders.docs) {
    writer.update(o.ref, { ownerId: "deleted", anonymised: true });
  }
  await writer.close();

  await getStorage().bucket().deleteFiles({ prefix: `users/${user.uid}/` });
});