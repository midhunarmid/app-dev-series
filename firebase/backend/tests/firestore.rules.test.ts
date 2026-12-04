import { assertFails, assertSucceeds, type RulesTestEnvironment } from "@firebase/rules-unit-testing";
import {
  collection, doc, getDoc, getDocs, limit, orderBy, query, serverTimestamp,
  setDoc, updateDoc, where, type Firestore,
} from "firebase/firestore";
import { afterAll, beforeAll, beforeEach, describe, test } from "vitest";
import { goodOrder, rulesEnv } from "./helpers";

let env: RulesTestEnvironment;
let alice: Firestore, bob: Firestore, staff: Firestore, nobody: Firestore;

beforeAll(async () => {
  env = await rulesEnv();
  alice = env.authenticatedContext("alice").firestore() as unknown as Firestore;
  bob = env.authenticatedContext("bob").firestore() as unknown as Firestore;
  staff = env.authenticatedContext("sam", { role: "staff" }).firestore() as unknown as Firestore;
  nobody = env.unauthenticatedContext().firestore() as unknown as Firestore;
});
afterAll(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "orders/o1"), { ...goodOrder("alice"), createdAt: new Date() });
    await setDoc(doc(db, "orders/o1/events/e1"), { status: "placed", at: new Date() });
    await setDoc(doc(db, "products/p_01"), { name: "Green tea", priceMinor: 899, stock: 5 });
  });
});

const mine = (db: Firestore, uid: string) =>
  query(collection(db, "orders"), where("ownerId", "==", uid), orderBy("createdAt", "desc"), limit(20));

describe("reading orders", () => {
  test("owners read their order", () => assertSucceeds(getDoc(doc(alice, "orders/o1"))));
  test("others can't", () => assertFails(getDoc(doc(bob, "orders/o1"))));
  test("signed-out users can't", () => assertFails(getDoc(doc(nobody, "orders/o1"))));
  test("staff can", () => assertSucceeds(getDoc(doc(staff, "orders/o1"))));
  test("the warm-up: listing all orders is denied", () =>
    assertFails(getDocs(collection(alice, "orders"))));
  test("listing with ownerId is allowed", () => assertSucceeds(getDocs(mine(alice, "alice"))));
  test("asking for someone else's list is denied", () => assertFails(getDocs(mine(alice, "bob"))));
  test("events follow their order", async () => {
    await assertSucceeds(getDocs(collection(alice, "orders/o1/events")));
    await assertFails(getDocs(collection(bob, "orders/o1/events")));
  });
});

describe("creating orders", () => {
  const create = (db: Firestore, data: object) =>
    setDoc(doc(db, "orders/new"), { ...data, createdAt: serverTimestamp() });

  test("accepts a good order", () => assertSucceeds(create(alice, goodOrder("alice"))));

  const bad: Record<string, object> = {
    "for someone else": { ownerId: "bob" },
    "already shipped": { status: "shipped" },
    "with an extra field": { isFree: true },
    "with no items": { items: [], itemCount: 0 },
    "with a wrong item count": { itemCount: 3 },
    "with a fractional total": { totalMinor: 9.99 },
    "with an unknown currency": { currency: "XYZ" },
  };
  for (const [name, patch] of Object.entries(bad)) {
    test(`rejects an order ${name}`, () => assertFails(create(alice, goodOrder("alice", patch))));
  }
  test("rejects a phone clock", () =>
    assertFails(setDoc(doc(alice, "orders/new"), { ...goodOrder("alice"), createdAt: new Date(0) })));
});

describe("updating orders", () => {
  test("owners edit the note", () =>
    assertSucceeds(updateDoc(doc(alice, "orders/o1"), { note: "Leave at the door", updatedAt: serverTimestamp() })));
  test("owners can't change the status", () =>
    assertFails(updateDoc(doc(alice, "orders/o1"), { status: "cancelled", updatedAt: serverTimestamp() })));
  test("owners add photos, but can't remove them", async () => {
    await assertSucceeds(updateDoc(doc(alice, "orders/o1"),
      { photoPaths: ["users/alice/orders/o1/p1.jpg"], updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(alice, "orders/o1"), { photoPaths: [], updatedAt: serverTimestamp() }));
  });
  test("staff change the status", () =>
    assertSucceeds(updateDoc(doc(staff, "orders/o1"), { status: "shipped", updatedAt: serverTimestamp() })));
  test("staff can't change the total", () =>
    assertFails(updateDoc(doc(staff, "orders/o1"), { totalMinor: 1 })));
});

describe("users and products", () => {
  test("users create only their own profile", async () => {
    await assertSucceeds(setDoc(doc(alice, "users/alice"),
      { displayName: "Alice", email: "a@example.com", createdAt: serverTimestamp() }));
    await assertFails(setDoc(doc(alice, "users/bob"),
      { displayName: "Bob", email: "b@example.com", createdAt: serverTimestamp() }));
  });
  test("no sneaking in a role", () =>
    assertFails(setDoc(doc(alice, "users/alice"),
      { displayName: "Alice", email: "a@example.com", role: "staff", createdAt: serverTimestamp() })));
  test("the catalogue is public, in pages", async () => {
    await assertSucceeds(getDocs(query(collection(nobody, "products"), limit(50))));
    await assertFails(getDocs(collection(nobody, "products"))); // no limit
  });
  test("stock can only go down", async () => {
    await assertSucceeds(updateDoc(doc(alice, "products/p_01"), { stock: 3 }));
    await assertFails(updateDoc(doc(alice, "products/p_01"), { stock: 100 }));
  });
});