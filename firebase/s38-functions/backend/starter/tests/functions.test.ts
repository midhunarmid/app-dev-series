import { getApps, initializeApp as initAdmin } from "firebase-admin/app";
import { getAuth as adminAuth } from "firebase-admin/auth";
import { getFirestore as adminDb } from "firebase-admin/firestore";
import { initializeApp } from "firebase/app";
import { connectAuthEmulator, getAuth, signInWithEmailAndPassword } from "firebase/auth";
import { connectFunctionsEmulator, getFunctions, httpsCallable } from "firebase/functions";
import { beforeAll, describe, expect, test } from "vitest";
import { goodOrder, waitFor } from "./helpers";

const PROJECT = "demo-orders";
if (!getApps().length) initAdmin({ projectId: PROJECT });
const db = adminDb();

async function signInAs(uid: string) {
  const email = `${uid}@example.com`;
  await adminAuth().createUser({ uid, email, password: "password123" }).catch(() => undefined);
  const app = initializeApp({ projectId: PROJECT, apiKey: "demo-key" }, `client-${uid}-${Date.now()}`);
  const auth = getAuth(app);
  connectAuthEmulator(auth, "http://127.0.0.1:9099", { disableWarnings: true });
  await signInWithEmailAndPassword(auth, email, "password123");
  const functions = getFunctions(app, "europe-west1");
  connectFunctionsEmulator(functions, "127.0.0.1", 5001);
  return functions;
}

const seed = (id: string, data: object) =>
  db.doc(`orders/${id}`).set({ ...data, createdAt: new Date() });

let alice: Awaited<ReturnType<typeof signInAs>>;
beforeAll(async () => { alice = await signInAs("alice"); });

describe("cancelOrder", () => {
  test("can't cancel a shipped order", async () => {
    await seed("f1", goodOrder("alice", { status: "shipped" }));
    await expect(httpsCallable(alice, "cancelOrder")({ orderId: "f1" }))
      .rejects.toMatchObject({ code: "functions/failed-precondition" });
  });

  test("cancelling twice is fine", async () => {
    await seed("f2", goodOrder("alice"));
    const cancel = httpsCallable(alice, "cancelOrder");
    await cancel({ orderId: "f2" });
    await expect(cancel({ orderId: "f2" })).resolves.toBeTruthy();
    expect((await db.doc("orders/f2").get()).get("status")).toBe("cancelled");
  });

  test("someone else's order looks like no order at all", async () => {
    await seed("f3", goodOrder("bob"));
    await expect(httpsCallable(alice, "cancelOrder")({ orderId: "f3" }))
      .rejects.toMatchObject({ code: "functions/not-found" });
  });

  test("bad input is rejected", async () => {
    await expect(httpsCallable(alice, "cancelOrder")({ orderId: 42 }))
      .rejects.toMatchObject({ code: "functions/invalid-argument" });
  });
});

describe("placeOrder", () => {
  test("prices come from the server, and a retry doesn't double-order", async () => {
    await db.doc("products/p_t1").set({ name: "Teapot", priceMinor: 2800, stock: 3, active: true });
    const place = httpsCallable(alice, "placeOrder");
    const input = { orderId: "client-made-0001", items: [{ productId: "p_t1", qty: 2 }] };
    await place(input);
    await place(input); // the app retried after a timeout
    const order = (await db.doc("orders/client-made-0001").get()).data()!;
    expect(order.totalMinor).toBe(5600);
    expect((await db.doc("products/p_t1").get()).get("stock")).toBe(1);
  });

  test("out of stock is a precondition, not a crash", async () => {
    await db.doc("products/p_t2").set({ name: "Cup", priceMinor: 500, stock: 0, active: true });
    await expect(httpsCallable(alice, "placeOrder")(
      { orderId: "client-made-0002", items: [{ productId: "p_t2", qty: 1 }] }))
      .rejects.toMatchObject({ code: "functions/failed-precondition" });
  });
});

describe("triggers", () => {
  test("a status change writes one event and sends one push", async () => {
    await db.doc("users/alice/tokens/token-1").set({ platform: "test" });
    await seed("t1", goodOrder("alice"));
    await db.doc("orders/t1").update({ status: "shipped" });

    const events = await waitFor(async () => {
      const s = await db.collection("orders/t1/events").get();
      return s.size > 0 ? s : undefined;
    });
    expect(events.size).toBe(1);
    expect(events.docs[0].get("ownerId")).toBe("alice");

    const sent = await waitFor(async () => {
      const s = await db.collection("_sent").where("data.link", "==",
        "https://shop.example.com/orders/t1").get();
      return s.size > 0 ? s : undefined;
    });
    expect(sent.docs[0].get("tokens")).toEqual(["token-1"]);
  });

  test("cancelling refunds once and emails once", async () => {
    await seed("t2", goodOrder("alice", { paymentId: "pay_1" }));
    await db.doc("orders/t2").update({ status: "cancelled" });
    await waitFor(async () => ((await db.doc("mail/refund-t2").get()).exists ? true : undefined));
    expect((await db.doc("_payments/refund-t2").get()).exists).toBe(true);
  });
});