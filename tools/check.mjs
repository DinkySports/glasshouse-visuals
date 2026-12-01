// Checks every visual in visuals/: the file reads, the name is free, the folder is tidy, and the
// shader compiles as the app will compile it. Run: node tools/check.mjs  (needs glslangValidator)
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { parse, listVisuals, slug, HEADER, FOOTER, HEADER_LINES, APP_VISUALS, MAX_SOURCE } from './visual.mjs';

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const problems = [];
const warnings = [];
const fail = (where, msg) => problems.push(`${where}: ${msg}`);

let compiler = true;
try { execFileSync('glslangValidator', ['--version'], { stdio: 'ignore' }); } catch (_) {
  compiler = false;
  warnings.push('glslangValidator is not installed, so shaders were not compiled (install glslang-tools).');
}

// names the app already uses: its own visuals and the shaders in built-in/
const taken = new Map(APP_VISUALS.map((n) => [n.toLowerCase(), 'a built-in visual']));
for (const f of fs.readdirSync(path.join(root, 'built-in')).filter((f) => f.endsWith('.glsl'))) {
  const r = parse(fs.readFileSync(path.join(root, 'built-in', f), 'utf8'));
  if (r.def) taken.set(r.def.name.toLowerCase(), 'a built-in visual');
}

const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'ghv-'));
for (const v of listVisuals(root)) {
  const where = `visuals/${v.id}`;
  if (v.id !== slug(v.id)) fail(where, 'use a lowercase folder name with dashes, like "my-visual"');
  if (v.sources.length !== 1) { fail(where, `needs exactly one .glsl or .glasshouse.json file (found ${v.sources.length})`); continue; }
  const extra = v.files.filter((f) => f !== v.sources[0] && f !== v.preview);
  if (extra.length) fail(where, `only the visual and its preview belong here; remove ${extra.join(', ')}`);
  if (!v.preview) fail(where, 'add a preview image: preview.png, preview.gif, preview.jpg or preview.webp');
  else if (fs.statSync(path.join(v.folder, v.preview)).size > 3 * 1024 * 1024) fail(where, 'the preview is over 3 MB');

  const file = path.join(v.folder, v.sources[0]);
  if (fs.statSync(file).size > MAX_SOURCE) { fail(where, 'the visual is over 64 KB'); continue; }
  const r = parse(fs.readFileSync(file, 'utf8'));
  if (r.error) { fail(where, r.error); continue; }
  const d = r.def;
  if (!d.author) fail(where, 'add // @author with your name or handle');
  if (!d.description) warnings.push(`${where}: no // @description; one sentence helps people pick it`);
  if (slug(d.name) !== v.id) fail(where, `the folder should be named "${slug(d.name)}" to match the visual's name "${d.name}"`);
  const clash = taken.get(d.name.toLowerCase());
  if (clash) fail(where, `the name "${d.name}" is already used by ${clash}`);
  taken.set(d.name.toLowerCase(), where);

  if (compiler) {
    const src = path.join(tmp, `${v.id}.frag`);
    fs.writeFileSync(src, HEADER + d.shader + FOOTER);
    try {
      execFileSync('glslangValidator', [src], { encoding: 'utf8' });
    } catch (e) {
      const log = String(e.stdout || e.message).split('\n')
        .filter((l) => /ERROR/.test(l) && !/compilation (terminated|errors)/.test(l))
        .map((l) => l.replace(/ERROR:\s*[^:]*:(\d+):/, (m, n) => `line ${Math.max(1, n - HEADER_LINES)}:`).trim());
      fail(where, `the shader doesn't compile:\n    ${log.slice(0, 8).join('\n    ') || 'unknown error'}`);
    }
  }
}
fs.rmSync(tmp, { recursive: true, force: true });

for (const w of warnings) console.log(`warning  ${w}`);
if (problems.length) {
  console.log(`\n${problems.length} problem${problems.length > 1 ? 's' : ''}:\n`);
  for (const p of problems) console.log(`  ✗ ${p}`);
  process.exit(1);
}
console.log(`All ${listVisuals(root).length} visuals look good.`);
