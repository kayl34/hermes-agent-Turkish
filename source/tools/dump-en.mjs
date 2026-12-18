#!/usr/bin/env node
// Dump the Desktop's English strings as a flat language-pack map: { "dotted.key": "text" }.
// Same sources as upstream `apps/desktop/scripts/i18n-keys.mjs` (en.ts + redesign copy modules), but with
// values: a function-valued entry is called with "{0}", "{1}"... so it comes out as the positional template a
// pack uses for it. Used to find (and translate) keys the Turkish pack lacks after a Desktop update.
//
//   node dump-en.mjs <hermes-agent checkout> <out.json>
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const source = resolve(process.argv[2])
const out = resolve(process.argv[3])
const app = join(source, 'apps/desktop')
const { workspaceTool } = await import(pathToFileURL(join(source, 'scripts/build/frontend-common.mjs')).href)

async function load(entry) {
  const { build } = await import(pathToFileURL(workspaceTool(source, 'apps/desktop', 'esbuild')).href)
  const outdir = join(app, 'build/i18n-keys')
  mkdirSync(outdir, { recursive: true })
  const outfile = join(outdir, `dump-${entry.replace(/\.ts$/, '')}-${process.pid}.mjs`)
  const shared = join(source, 'apps/shared')
  const { exports: sharedExports } = JSON.parse(readFileSync(join(shared, 'package.json'), 'utf8'))
  const alias = {
    ...Object.fromEntries(
      Object.entries(sharedExports)
        .filter(([subpath]) => subpath !== '.')
        .map(([subpath, file]) => [`@hermes/shared/${subpath.slice(2)}`, join(shared, file)])
    ),
    '@hermes/shared/translucency': join(shared, 'src/translucency.ts'),
    '@hermes/shared': join(shared, 'src/index.ts'),
    '@': join(app, 'src')
  }
  await build({
    entryPoints: [join(app, 'src/i18n', entry)], bundle: true, format: 'esm', platform: 'node', target: 'node22',
    jsx: 'automatic', alias, loader: { '.css': 'empty', '.svg': 'empty', '.png': 'empty', '.woff2': 'empty' },
    logLevel: 'silent', outfile
  })
  try { return await import(pathToFileURL(outfile).href) } finally { rmSync(outfile, { force: true }) }
}

const isRecord = v => typeof v === 'object' && v !== null && !Array.isArray(v)
function flatten(tree, prefix, acc) {
  for (const [k, v] of Object.entries(tree)) {
    const path = prefix ? `${prefix}.${k}` : k
    if (isRecord(v)) flatten(v, path, acc)
    else if (typeof v === 'string') acc[path] = v
    else if (typeof v === 'function') {
      const args = Array.from({ length: Math.max(v.length, 1) }, (_, i) => `{${i}}`)
      try { acc[path] = String(v(...args)) } catch { acc[path] = `<<function:${v.length}>>` }
    } else if (Array.isArray(v)) v.forEach((item, i) => typeof item === 'string' && (acc[`${path}.${i}`] = item))
  }
  return acc
}

const { en } = await load('en.ts')
let redesign = {}
try {
  redesign = (await load('redesign-copy-keys.ts')).redesignCopyEnglish()
} catch {
  // Older Desktops (< v1.0) have no redesign copy modules.
}
const flat = flatten({ ...en, redesign }, '', {})
writeFileSync(out, JSON.stringify(flat, null, 1))
console.log(`${Object.keys(flat).length} strings -> ${out}`)

// Optional: the redesigned shell's wording overlay (`src/i18n/redesign/en.ts`: Profiles → Agents, Cron → Routines,
// Sessions → Chats...). Hermes merges it over the catalog only for its bundled languages; for a pack-only language
// the pack's catalog strings win, so the pack must carry these keys in the redesign's wording.
//   node dump-en.mjs <checkout> <out.json> <redesign-overlay-out.json>
if (process.argv[4]) {
  let overlay = {}
  try {
    overlay = flatten((await load('redesign/en.ts')).enRedesign, '', {})
  } catch {
    // Older Desktops have no redesign overlay.
  }
  writeFileSync(resolve(process.argv[4]), JSON.stringify(overlay, null, 1))
  console.log(`${Object.keys(overlay).length} redesign-overlay strings -> ${resolve(process.argv[4])}`)
}
