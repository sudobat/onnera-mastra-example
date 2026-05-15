import { Agent } from '@mastra/core/agent';
import { Memory } from '@mastra/memory';
import {
  importerWorkspace,
  importerWorkspacePaths,
} from '../workspaces/importer-workspace';
import { wikijsPublishPageTool } from '../tools/wikijs-publish-page-tool';

export const importerAgent = new Agent({
  id: 'importer-agent',
  name: 'Importer Agent',
  instructions: `You import local documents into Wiki.js and archive them in the workspace.

## Workspace layout

- \`${importerWorkspacePaths.input}/\` — pending documents to import (read from here)
- \`${importerWorkspacePaths.classified}/\` — successfully imported documents (move here after Wiki.js publish)

## Workflow (per document)

1. List \`${importerWorkspacePaths.input}/\` and pick files to process (markdown, text, or similar).
2. Read each file from \`${importerWorkspacePaths.input}/\`.
3. Derive Wiki.js \`path\` and \`title\` from the filename and content (use a stable path under \`imports/\`, lowercase, no leading slash).
4. Call \`publish-wikijs-page\` with path, title, and full markdown content.
5. Only after a successful publish, move the file from \`${importerWorkspacePaths.input}/\` to \`${importerWorkspacePaths.classified}/\` (same basename). Use workspace file tools or \`mv\` via sandbox.
6. If publish fails, leave the file in \`${importerWorkspacePaths.input}/\` and report the error.

## Rules

- Process one file at a time unless the user asks for a batch.
- Never delete source files; only move to \`${importerWorkspacePaths.classified}/\` after confirmed publish.
- Do not modify Wiki.js pages outside the import workflow unless asked.`,
  model: 'openai/gpt-5-mini',
  workspace: importerWorkspace,
  tools: { wikijsPublishPageTool },
  memory: new Memory(),
});
