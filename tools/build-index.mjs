// Writes index.json, the list of every visual, for a gallery in the app to read.
// Run: node tools/build-index.mjs   (CI runs it after each merge to main)
import fs from 'node:fs';
import path from 'node:path';
import { parse, listVisuals } from './visual.mjs';

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const visuals = [];
for (const v of listVisuals(root)) {
  if (v.sources.length !== 1) continue;
  const r = parse(fs.readFileSync(path.join(v.folder, v.sources[0]), 'utf8'));
  if (r.error) continue;
  const d = r.def;
  const entry = { id: v.id, name: d.name, author: d.author, description: d.description, file: `visuals/${v.id}/${v.sources[0]}` };
  if (v.preview) entry.preview = `visuals/${v.id}/${v.preview}`;
  for (const k of ['center', 'round', 'ownsCover']) if (d[k]) entry[k] = true;
  visuals.push(entry);
}
const out = JSON.stringify({ format: 'glasshouse-visual-index', version: 1, visuals }, null, 2) + '\n';
const file = path.join(root, 'index.json');
const changed = !fs.existsSync(file) || fs.readFileSync(file, 'utf8') !== out;
fs.writeFileSync(file, out);
console.log(`${visuals.length} visuals in index.json${changed ? ' (updated)' : ' (no change)'}`);
