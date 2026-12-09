// Synchronously load .env before any other module evaluates process.env at import time.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const rootDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const envPath = path.join(rootDir, ".env");

try {
  const raw = fs.readFileSync(envPath, "utf8");
  for (const line of raw.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#")) continue;
    const match = trimmed.match(/^([A-Z0-9_]+)\s*=\s*(.*)$/);
    if (!match) continue;
    const [, key, rawVal] = match;
    // Preserve any environment variable already passed by Docker / AWS runtime.
    if (process.env[key] === undefined || process.env[key] === "") {
      process.env[key] = rawVal.replace(/^["']|["']$/g, "").trim();
    }
  }
} catch {
  // .env file is optional when variables are injected via container environment
}

