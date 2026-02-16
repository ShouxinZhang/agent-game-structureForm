import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const metadataPath = path.join(root, 'docs', 'repo_metadata.json');
const outputPath = path.join(root, 'docs', 'repo_structure.md');

if (!fs.existsSync(metadataPath)) {
  throw new Error('docs/repo_metadata.json 不存在，请先执行 scan.mjs --update');
}

const metadata = JSON.parse(fs.readFileSync(metadataPath, 'utf-8'));

function buildTree(paths) {
  const tree = {};
  for (const item of paths) {
    const segments = item.split('/');
    let current = tree;
    for (const segment of segments) {
      current[segment] ??= {};
      current = current[segment];
    }
  }

  function print(node, prefix = '') {
    const names = Object.keys(node).sort();
    const lines = [];
    names.forEach((name, index) => {
      const last = index === names.length - 1;
      const branch = `${prefix}${last ? '└── ' : '├── '}${name}`;
      lines.push(branch);
      const childPrefix = `${prefix}${last ? '    ' : '│   '}`;
      lines.push(...print(node[name], childPrefix));
    });
    return lines;
  }

  return print(tree).join('\n');
}

const lines = [
  '# 仓库结构文档',
  '',
  `更新时间: ${new Date().toISOString()}`,
  '',
  '## 自动生成目录树（请勿手工改写此段）',
  '```text',
  buildTree(metadata.directories),
  '```',
  '',
  '## 关键文件',
  ...metadata.files.slice(0, 80).map((item) => `- ${item.path}`),
  '',
  '## 说明',
  '- 该文档由 scripts/repo-metadata/scripts/generate-structure-md.mjs 自动生成。'
];

fs.mkdirSync(path.dirname(outputPath), { recursive: true });
fs.writeFileSync(outputPath, `${lines.join('\n')}\n`, 'utf-8');
console.log(`structure doc updated: ${path.relative(root, outputPath)}`);
