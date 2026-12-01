// Writes index.json, the list of every visual, which the gallery in the app reads
// (Options → Community → Browse the gallery).
// Run: node tools/build-index.mjs   (CI runs it after each merge to main)
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { parse, listVisuals } from './visual.mjs';

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const visuals = [];
for (const v of listVisuals(root)) {
  if (v.sources.length !== 1) continue;
  const bytes = fs.readFileSync(path.join(v.folder, v.sources[0]));
  const r = parse(bytes.toString('utf8'));
  if (r.error) continue;
  const d = r.def;
  // sha: a short fingerprint of the file, so the app can tell when a visual has been updated
  const sha = crypto.createHash('sha256').update(bytes).digest('hex').slice(0, 12);
  const entry = { id: v.id, name: d.name, author: d.author, description: d.description, file: `visuals/${v.id}/${v.sources[0]}`, sha };
  if (v.preview) entry.preview = `visuals/${v.id}/${v.preview}`;
  for (const k of ['center', 'round', 'ownsCover']) if (d[k]) entry[k] = true;
  visuals.push(entry);
}
const out = JSON.stringify({ format: 'glasshouse-visual-index', version: 1, visuals }, null, 2) + '\n';
const file = path.join(root, 'index.json');
const changed = !fs.existsSync(file) || fs.readFileSync(file, 'utf8') !== out;
fs.writeFileSync(file, out);
console.log(`${visuals.length} visuals in index.json${changed ? ' (updated)' : ' (no change)'}`);
