// Seeds the running emulators with users, products and orders.
//   npm run emulators   (in one terminal)
//   npm run seed        (in another)
process.env.FIRESTORE_EMULATOR_HOST ??= "127.0.0.1:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= "127.0.0.1:9099";

import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore, Timestamp } from "firebase-admin/firestore";

initializeApp({ projectId: "demo-orders" });
const db = getFirestore();
const auth = getAuth();

const users = [
  { uid: "alice", email: "alice@example.com", displayName: "Alice" },
  { uid: "bob", email: "bob@example.com", displayName: "Bob" },
  { uid: "sam", email: "sam@example.com", displayName: "Sam (staff)", role: "staff" },
];
const products = [
  ["p_01", "Green tea", 899], ["p_02", "Black tea", 799], ["p_03", "Teapot", 2800],
  ["p_04", "Cup", 500], ["p_05", "Honey", 650], ["p_06", "Matcha", 1499],
] as const;
const statuses = ["placed", "on_hold", "shipped", "delivered", "cancelled"];

for (const u of users) {
  await auth.createUser({ uid: u.uid, email: u.email, password: "password123", displayName: u.displayName })
    .catch(() => undefined);
  if (u.role) await auth.setCustomUserClaims(u.uid, { role: u.role });
  await db.doc(`users/${u.uid}`).set({ displayName: u.displayName, email: u.email, createdAt: Timestamp.now() });
}
for (const [id, name, priceMinor] of products) {
  await db.doc(`products/${id}`).set({ name, priceMinor, stock: 25, active: true });
}

const batch = db.batch();
for (let i = 1; i <= 25; i++) {
  const owner = i <= 20 ? "alice" : "bob";
  const [pid, name, price] = products[i % products.length];
  const qty = (i % 3) + 1;
  const status = statuses[i % statuses.length];
  const ref = db.doc(`orders/seed-${String(i).padStart(3, "0")}`);
  batch.set(ref, {
    ownerId: owner,
    number: `A-${1000 + i}`,
    status,
    items: [{ productId: pid, name, qty, priceMinor: price }],
    itemCount: 1,
    totalMinor: price * qty,
    currency: "EUR",
    ...(i % 4 === 0 ? {} : { note: "Leave with a neighbour" }), // some orders have no note
    ...(status === "shipped" && i % 2 === 0 ? { eta: "2026-03-10" } : {}), // most have no ETA
    createdAt: Timestamp.fromMillis(Date.UTC(2026, 1, 1) + i * 86_400_000),
  });
  batch.set(ref.collection("events").doc("e1"), {
    status: "placed", ownerId: owner, at: Timestamp.fromMillis(Date.UTC(2026, 1, 1) + i * 86_400_000),
  });
  if (status === "on_hold") {
    batch.set(ref.collection("events").doc("e2"), {
      status: "on_hold", reason: "address", ownerId: owner,
      at: Timestamp.fromMillis(Date.UTC(2026, 1, 2) + i * 86_400_000),
    });
  }
}
await batch.commit();
console.log("Seeded 3 users (password123), 6 products and 25 orders.");