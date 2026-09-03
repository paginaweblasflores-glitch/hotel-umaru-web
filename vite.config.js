import { resolve } from 'path';
import { defineConfig } from 'vite';
import fs from 'fs';

function getHtmlInputs() {
  const inputs = {
    main: resolve(__dirname, 'index.html')
  };

  const ignoredDirs = new Set(['dist', 'node_modules', '.git', '.agents', 'public', 'tmp_pdf_text', 'docs', 'scratch']);

  const scan = (dir) => {
    const entries = fs.readdirSync(dir, { withFileTypes: true });
    for (const entry of entries) {
      if (entry.isDirectory()) {
        if (!ignoredDirs.has(entry.name)) {
          scan(resolve(dir, entry.name));
        }
      } else if (entry.isFile() && entry.name.endsWith('.html')) {
        const fullPath = resolve(dir, entry.name);
        if (fullPath !== resolve(__dirname, 'index.html')) {
          const rel = fullPath
            .replace(__dirname + '\\', '')
            .replace(__dirname + '/', '')
            .replace(/\\/g, '/');
          const key = rel.replace('.html', '').replace(/\//g, '_');
          inputs[key] = fullPath;
        }
      }
    }
  };

  scan(__dirname);
  return inputs;
}

export default defineConfig({
  build: {
    rollupOptions: {
      input: getHtmlInputs()
    }
  },
  server: {
    port: 5173,
    host: '127.0.0.1'
  }
});
