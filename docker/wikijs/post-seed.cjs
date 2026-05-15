#!/usr/bin/env node
/**
 * Renderiza páginas insertadas por SQL y reconstruye el árbol de navegación.
 * Ejecutar dentro del contenedor wiki: node /seed/post-seed.mjs
 */
process.chdir('/wiki');

global.WIKI = {
  ROOTPATH: '/wiki',
  SERVERPATH: '/wiki/server',
  config: {
    db: {
      type: process.env.DB_TYPE,
      host: process.env.DB_HOST,
      port: Number.parseInt(process.env.DB_PORT, 10),
      user: process.env.DB_USER,
      pass: process.env.DB_PASS,
      db: process.env.DB_NAME,
      ssl: false,
    },
    lang: { code: 'en' },
  },
  configSvc: {
    loadFromDb: async () => {},
    applyFlags: async () => {},
  },
  logger: {
    info: (...args) => console.log(...args),
    warn: (...args) => console.warn(...args),
    error: (...args) => console.error(...args),
  },
  data: {},
};

const renderPage = require('/wiki/server/jobs/render-page.js');
const rebuildTree = require('/wiki/server/jobs/rebuild-tree.js');

async function main() {
  WIKI.models = require('/wiki/server/core/db').init();
  await WIKI.configSvc.loadFromDb();
  await WIKI.configSvc.applyFlags();

  const pages = await WIKI.models.pages.query().select('id', 'path').orderBy('id');
  console.log(`Rendering ${pages.length} pages...`);

  for (const page of pages) {
    try {
      await renderPage(page.id);
    } catch (err) {
      console.error(`Failed to render page ${page.id} (${page.path}):`, err.message);
    }
  }

  await rebuildTree();
  await WIKI.models.knex.destroy();
  console.log('Post-seed complete.');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
