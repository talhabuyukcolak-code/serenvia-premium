import { copyFileSync, existsSync, mkdirSync } from 'node:fs';

const outputDirectory = 'dist';
const indexFile = `${outputDirectory}/index.html`;
const fallbackFile = `${outputDirectory}/404.html`;

if (!existsSync(indexFile)) {
  throw new Error('Build output was not found. Run Vite before creating the Pages fallback.');
}

mkdirSync(outputDirectory, { recursive: true });
copyFileSync(indexFile, fallbackFile);
console.log('Created GitHub Pages SPA fallback: dist/404.html');
