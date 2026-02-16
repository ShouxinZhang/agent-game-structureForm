import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const outputPath = path.join(root, 'docs', 'repo_metadata.json');
const ignored = new Set(['.git', 'node_modules', '.next']);

function walk(dir, result) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  for (const entry of entries) {
    if (ignored.has(entry.name)) {
      continue;
    }

    const absPath = path.join(dir, entry.name);
    const relPath = path.relative(root, absPath).replaceAll('\\', '/');

    if (entry.isDirectory()) {
      result.directories.push(relPath);
      walk(absPath, result);
    } else {
      const stats = fs.statSync(absPath);
      result.files.push({
        path: relPath,
        size: stats.size
      });
    }
  }
}

const metadata = {
  generatedAt: new Date().toISOString(),
  directories: [],
  files: []
};

walk(root, metadata);
metadata.directories.sort();
metadata.files.sort((a, b) => a.path.localeCompare(b.path));

if (process.argv.includes('--update')) {
  fs.mkdirSync(path.dirname(outputPath), { recursive: true });
  fs.writeFileSync(outputPath, `${JSON.stringify(metadata, null, 2)}\n`, 'utf-8');
  console.log(`metadata updated: ${path.relative(root, outputPath)}`);
} else {
  console.log(JSON.stringify(metadata, null, 2));
}
