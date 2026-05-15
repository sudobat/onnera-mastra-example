import { createHash } from 'node:crypto';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { createTool } from '@mastra/core/tools';
import { z } from 'zod';
import pg from 'pg';

const execFileAsync = promisify(execFile);

const { Pool } = pg;

function contentHash(content: string): string {
  return createHash('sha1').update(content).digest('hex');
}

function isoNow(): string {
  return new Date().toISOString();
}

function wikiDbPool(): pg.Pool {
  const password = process.env.WIKIJS_DB_PASSWORD;
  if (!password) {
    throw new Error('WIKIJS_DB_PASSWORD is not set');
  }

  return new Pool({
    host: process.env.WIKIJS_DB_HOST ?? 'localhost',
    port: Number.parseInt(process.env.WIKIJS_DB_PORT ?? '5432', 10),
    database: process.env.WIKIJS_DB_NAME ?? 'wiki',
    user: process.env.WIKIJS_DB_USER ?? 'wikijs',
    password,
  });
}

async function runWikijsPostSeed(): Promise<void> {
  const container = process.env.WIKIJS_CONTAINER_NAME ?? 'wikijs';
  const script = process.env.WIKIJS_POST_SEED_SCRIPT ?? '/seed/post-seed.cjs';

  try {
    await execFileAsync('docker', ['exec', container, 'node', script], {
      timeout: 120_000,
    });
  } catch (error) {
    const message =
      error instanceof Error ? error.message : 'post-seed failed';
    console.warn(
      `[wikijs-publish] post-seed skipped (${message}). Page is in DB; run render manually if needed.`,
    );
  }
}

export const wikijsPublishPageTool = createTool({
  id: 'publish-wikijs-page',
  description:
    'Create or update a published Wiki.js markdown page. Runs post-seed render when the Wiki.js container is available.',
  inputSchema: z.object({
    path: z
      .string()
      .describe('Wiki path without leading slash, e.g. imports/my-doc'),
    title: z.string().describe('Page title'),
    content: z.string().describe('Markdown body'),
    description: z.string().optional().describe('Short page description'),
  }),
  outputSchema: z.object({
    pageId: z.number(),
    path: z.string(),
    created: z.boolean(),
  }),
  execute: async (inputData) => {
    const pool = wikiDbPool();
    const now = isoNow();
    const hash = contentHash(inputData.content);
    const authorId = Number.parseInt(
      process.env.WIKIJS_DEFAULT_AUTHOR_ID ?? '1',
      10,
    );

    try {
      const existing = await pool.query<{ id: number }>(
        'SELECT id FROM pages WHERE path = $1',
        [inputData.path],
      );

      let pageId: number;
      let created: boolean;

      if (existing.rows[0]) {
        pageId = existing.rows[0].id;
        created = false;
        await pool.query(
          `UPDATE pages SET
            title = $2,
            description = $3,
            content = $4,
            hash = $5,
            "updatedAt" = $6,
            "isPublished" = true
          WHERE id = $1`,
          [
            pageId,
            inputData.title,
            inputData.description ?? '',
            inputData.content,
            hash,
            now,
          ],
        );
      } else {
        const inserted = await pool.query<{ id: number }>(
          `INSERT INTO pages (
            path, hash, title, description,
            "isPrivate", "isPublished",
            content, "contentType",
            "createdAt", "updatedAt",
            "editorKey", "localeCode",
            "authorId", "creatorId", extra
          ) VALUES (
            $1, $2, $3, $4,
            false, true,
            $5, 'markdown',
            $6, $6,
            'markdown', 'en',
            $7, $7, '{}'::json
          )
          RETURNING id`,
          [
            inputData.path,
            hash,
            inputData.title,
            inputData.description ?? '',
            inputData.content,
            now,
            authorId,
          ],
        );
        pageId = inserted.rows[0]!.id;
        created = true;
      }

      await runWikijsPostSeed();

      return { pageId, path: inputData.path, created };
    } finally {
      await pool.end();
    }
  },
});
