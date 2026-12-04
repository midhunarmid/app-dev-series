// Imported first by index.ts, so these run before any function is defined.
import { initializeApp } from "firebase-admin/app";
import { setGlobalOptions } from "firebase-functions/v2";

initializeApp(); // no keys: uses the runtime's own identity, or the emulators

setGlobalOptions({
  region: "europe-west1", // near users and the database
  maxInstances: 10,       // a ceiling on runaway costs (session 38)
});