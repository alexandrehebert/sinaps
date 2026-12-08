// Inventory file roles and declarations without treating an absent literal edge as dead code.
import { createHash } from 'node:crypto';
import { lstatSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, extname, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const evidence = dirname(fileURLToPath(import.meta.url));
const project = resolve(evidence, '../../..');
const output = resolve(evidence, 'file-catalog.jsonl');
const graph = JSON.parse(readFileSync(resolve(evidence, 'foxtrot-static-dependencies.json'), 'utf8'));
const reachable = new Set(graph.reachable_resources);
const paths = [];

function walk(directory) {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = resolve(directory, entry.name);
        if (path === output || path === resolve(project, '.godot') || path === resolve(project, '.venv')) continue;
        if (entry.isDirectory()) walk(path);
        else paths.push(path);
    }
}

function category(path) {
    if (path.endsWith('.import')) return 'import-sidecar';
    if (path.endsWith('.uid')) return 'uid-sidecar';
    if (path.endsWith('.pyc')) return 'python-bytecode';
    if (path.startsWith('archive/')) return 'archive';
    if (path.startsWith('docs/audit/evidence/')) return 'audit-evidence';
    if (path.startsWith('art/source/')) return 'art-source';
    if (path.startsWith('art/')) return 'art-other';
    if (path.startsWith('game/')) return 'game-resource';
    if (path.startsWith('debug/')) return 'debug-resource';
    if (path.startsWith('tests/')) return 'test';
    if (path.startsWith('tools/')) return 'tool';
    if (path.startsWith('animation/')) return 'animation-source';
    if (path.startsWith('localization/')) return 'localization';
    return 'project-document-or-config';
}

function declarations(content, ext) {
    let pattern;
    if (ext === '.gd') pattern = /^(?:(?:static )?func|class|class_name|signal|enum)\s+([A-Za-z_][A-Za-z_0-9]*)/gm;
    else if (ext === '.gdshader' || ext === '.gdshaderinc') pattern = /^(?:uniform\s+\w+\s+|(?:void|float|vec[234]|bool|int)\s+)([A-Za-z_][A-Za-z_0-9]*)/gm;
    else if (ext === '.py') pattern = /^(?:async\s+)?(?:def|class)\s+([A-Za-z_][A-Za-z_0-9]*)/gm;
    else return [];
    return [...content.matchAll(pattern)].map(match => match[1]);
}

walk(project);
paths.sort();
const records = paths.map(path => {
    const name = relative(project, path).split(sep).join('/');
    const info = lstatSync(path, { throwIfNoEntry: false });
    if (!info || !info.isFile()) return { path: name, category: 'non-file-entry' };
    const bytes = readFileSync(path);
    const ext = extname(name);
    return {
        path: name,
        category: category(name),
        literal_graph: reachable.has(name) ? 'reachable-in-initial-snapshot' : 'not-in-initial-literal-graph',
        bytes: bytes.length,
        sha256: createHash('sha256').update(bytes).digest('hex'),
        declarations: ['.gd', '.gdshader', '.gdshaderinc', '.py'].includes(ext)
            ? declarations(bytes.toString('utf8'), ext) : [],
    };
});
writeFileSync(output, records.map(record => JSON.stringify(record)).join('\n') + '\n');
const counts = {};
for (const record of records) counts[record.category] = (counts[record.category] || 0) + 1;
console.log(JSON.stringify({ files: records.length, categories: counts }, null, 2));
