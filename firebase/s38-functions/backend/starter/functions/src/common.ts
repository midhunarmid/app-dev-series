import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";
import type { ZodType } from "zod";

export const db = () => getFirestore();
export const now = () => FieldValue.serverTimestamp();
export const SHIPPED = ["shipped", "delivered"];
export const isEmulator = process.env.FUNCTIONS_EMULATOR === "true";

/** Validate untrusted input. Never trust req.data (session 38). */
export function parseOrThrow<T>(schema: ZodType<T>, data: unknown): T {
  const result = schema.safeParse(data);
  if (!result.success) throw new HttpsError("invalid-argument", "Invalid request.");
  return result.data;
}

/** Firestore's create() fails with ALREADY_EXISTS (code 6) if the document exists. */
export function ignoreAlreadyExists(e: unknown): void {
  if ((e as { code?: number }).code !== 6) throw e;
}

export function requireUid(auth: { uid: string } | undefined): string {
  if (!auth?.uid) throw new HttpsError("unauthenticated", "Sign in.");
  return auth.uid;
}