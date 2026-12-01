// Reads a Glasshouse visual file the same way the app does (ytm-visualizer/shader-host.js), so a
// file that passes here imports in the app. Keep the rules and HEADER in step with shader-host.js.
import fs from 'node:fs';
import path from 'node:path';

export const MAX_SOURCE = 64 * 1024;

// What the app wraps around every shader before compiling it.
export const HEADER = `#version 300 es
precision highp float;
precision highp int;
uniform vec3 iResolution;
uniform float iTime, iClock, iBass, iMid, iTreble, iEnergy, iSBass, iSMid, iSTreble, iSEnergy, iBeat, iPunch, iHasCover, iIntensity;
uniform vec3 iPalette[4];
uniform vec3 iFocus;
uniform sampler2D iChannel0;
uniform sampler2D iChannel1;
out vec4 glh_out;
`;
export const FOOTER = `
void main() { vec4 c = vec4(0.0, 0.0, 0.0, 1.0); mainImage(c, gl_FragCoord.xy); glh_out = vec4(c.rgb, 1.0); }
`;
export const HEADER_LINES = HEADER.split('\n').length - 1;

// Names of the visuals drawn by the app itself, which a community visual can't reuse.
export const APP_VISUALS = ['Aurora', 'Backdrop', 'Northern', 'Lava', 'Bokeh', 'Fireflies', 'Ripples', 'Rain', 'Waves', 'Silk',
  'Vinyl', 'Halo', 'Liquid', 'Sunburst', 'Orbits', 'Pulse', 'Spectrum', 'Equalizer', 'Pixels', 'Meters', 'Horizon', 'Ridges',
  'Tunnel', 'Stars', 'Prism', 'Spiro', 'Wireframe', 'Globe', 'Helix', 'Mosaic', 'Kaleido', 'Flow', 'Fountain', 'Confetti'];

const str = (v, max) => (typeof v === 'string' ? v.replace(/[\u0000-\u001f\u007f]/g, ' ').trim().slice(0, max) : '');
const flag = (v) => v === true || v === 'true' || v === 'yes' || v === 1;
const num = (v, lo, hi) => { const n = Number(v); return isFinite(n) && n > 0 ? Math.min(hi, Math.max(lo, n)) : 0; };

// Returns { def } or { error }, exactly like shader-host.js parse().
export function parse(text) {
  text = String(text || '').replace(/^﻿/, '').replace(/\r\n?/g, '\n');
  if (!text.trim()) return { error: 'The file is empty.' };
  if (text.length > MAX_SOURCE) return { error: `The file is too big (the limit is ${MAX_SOURCE / 1024} KB).` };
  let raw;
  if (/^\s*\{/.test(text)) {
    try { raw = JSON.parse(text); } catch (e) { return { error: `The JSON doesn't read: ${e.message}` }; }
    if (!raw || typeof raw !== 'object') return { error: 'The JSON file has no visual in it.' };
    if (raw.format && raw.format !== 'glasshouse-visual') return { error: 'This JSON file is not a Glasshouse visual.' };
  } else {
    raw = { shader: text };
    for (const m of text.matchAll(/^\s*\/\/\s*@(\w+)[ \t]*(.*)$/gm)) raw[m[1]] = m[2].trim() === '' ? true : m[2].trim();
  }
  const shader = typeof raw.shader === 'string' ? raw.shader : '';
  if (!shader.trim()) return { error: 'There is no shader in this file.' };
  if (!/\bvoid\s+mainImage\s*\(/.test(shader)) return { error: 'The shader needs a mainImage(out vec4 fragColor, in vec2 fragCoord) function.' };
  if (/^\s*#\s*version/m.test(shader)) return { error: 'Leave out the #version line; Glasshouse adds it.' };
  const name = str(raw.name, 32);
  if (!name) return { error: 'The visual needs a name (// @name Something).' };
  return {
    def: {
      name, author: str(raw.author, 48), description: str(raw.description, 200),
      center: flag(raw.center), round: flag(raw.round), ownsCover: flag(raw.ownsCover),
      coverScale: num(raw.coverScale, 0.2, 1.5), shader,
    },
  };
}

// Every visual folder: visuals/<folder>/ holding one .glsl or .glasshouse.json file and a preview.
export function listVisuals(root) {
  const dir = path.join(root, 'visuals');
  return fs.readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => {
    const folder = path.join(dir, d.name);
    const files = fs.readdirSync(folder);
    const sources = files.filter((f) => /\.(glsl|frag)$|\.glasshouse\.json$/i.test(f));
    const preview = files.find((f) => /^preview\.(png|gif|jpe?g|webp)$/i.test(f)) || '';
    return { id: d.name, folder, sources, preview, files };
  }).sort((a, b) => a.id.localeCompare(b.id));
}

export const slug = (name) => name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
