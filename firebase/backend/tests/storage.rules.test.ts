import { assertFails, assertSucceeds, type RulesTestEnvironment } from "@firebase/rules-unit-testing";
import { doc, setDoc } from "firebase/firestore";
import { ref, uploadBytes, type FirebaseStorage } from "firebase/storage";
import { afterAll, beforeAll, describe, test } from "vitest";
import { goodOrder, rulesEnv } from "./helpers";

let env: RulesTestEnvironment;
let alice: FirebaseStorage;
const small = new Uint8Array(10_000);
const sixMegabytes = new Uint8Array(6 * 1024 * 1024);
const jpeg = { contentType: "image/jpeg" };

beforeAll(async () => {
  // Cross-service rules read Firestore in the emulators' own project.
  env = await rulesEnv("demo-orders");
  alice = env.authenticatedContext("alice").storage() as unknown as FirebaseStorage;
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), "orders/o1"), goodOrder("alice"));
    await setDoc(doc(ctx.firestore(), "orders/o2"), goodOrder("bob"));
  });
});
afterAll(() => env.cleanup());

describe("order photos", () => {
  test("a small JPEG in your own order's folder", () =>
    assertSucceeds(uploadBytes(ref(alice, "users/alice/orders/o1/p1.jpg"), small, jpeg)));
  test("not into someone else's folder", () =>
    assertFails(uploadBytes(ref(alice, "users/bob/orders/o2/p1.jpg"), small, jpeg)));
  test("not onto someone else's order", () =>
    assertFails(uploadBytes(ref(alice, "users/alice/orders/o2/p1.jpg"), small, jpeg)));
  test("not 6 MB", () =>
    assertFails(uploadBytes(ref(alice, "users/alice/orders/o1/p2.jpg"), sixMegabytes, jpeg)));
  test("not a video", () =>
    assertFails(uploadBytes(ref(alice, "users/alice/orders/o1/p3.mp4"), small, { contentType: "video/mp4" })));
});