import { readFileSync } from "node:fs";
import { initializeTestEnvironment, type RulesTestEnvironment } from "@firebase/rules-unit-testing";

export const goodOrder = (ownerId: string, patch: Record<string, unknown> = {}) => ({
  ownerId,
  number: "A-1042",
  status: "placed",
  items: [{ productId: "p_01", name: "Green tea", qty: 2, priceMinor: 899 }],
  itemCount: 1,
  totalMinor: 1798,
  currency: "EUR",
  ...patch,
});

/** Rules tests use their own project ID, so they never touch the functions tests' data. */
export function rulesEnv(projectId = "demo-rules"): Promise<RulesTestEnvironment> {
  return initializeTestEnvironment({
    projectId,
    firestore: { rules: readFileSync("firestore.rules", "utf8") },
    storage: { rules: readFileSync("storage.rules", "utf8") },
  });
}

export async function waitFor<T>(read: () => Promise<T | undefined>, ms = 15_000): Promise<T> {
  const until = Date.now() + ms;
  while (Date.now() < until) {
    const value = await read();
    if (value !== undefined) return value;
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("timed out waiting for a condition");
}