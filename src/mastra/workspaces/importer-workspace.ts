import path from 'node:path';
import fs from 'node:fs';
import { Workspace, LocalFilesystem, LocalSandbox } from '@mastra/core/workspace';

function findProjectRoot(): string {
  if (process.env.MASTRA_PROJECT_ROOT) {
    return path.resolve(process.env.MASTRA_PROJECT_ROOT);
  }
  let dir = process.cwd();
  for (let i = 0; i < 25; i++) {
    if (fs.existsSync(path.join(dir, 'package.json'))) {
      return dir;
    }
    const parent = path.dirname(dir);
    if (parent === dir) {
      break;
    }
    dir = parent;
  }
  return process.cwd();
}

/**
 * Mastra Studio lists `mastra.getWorkspace()` — set `workspace` on `new Mastra({...})`
 * with this same instance. Agent-only workspaces do not show up in the Workspaces UI.
 *
 * `IMPORTER_WORKSPACE_ROOT` overrides the importer folder; otherwise we use
 * `<project root>/src/mastra/workspaces/importer` (project root = first package.json
 * walking up from cwd).
 */
const importerRoot = path.resolve(
  process.env.IMPORTER_WORKSPACE_ROOT ??
    path.join(findProjectRoot(), 'src/mastra/workspaces/importer'),
);

export const importerWorkspace = new Workspace({
  id: 'importer-workspace',
  name: 'Importer documents (Wiki.js)',
  filesystem: new LocalFilesystem({
    basePath: importerRoot,
  }),
  sandbox: new LocalSandbox({
    workingDirectory: importerRoot,
  }),
});

export const importerWorkspacePaths = {
  root: importerRoot,
  input: 'input',
  classified: 'classified',
} as const;
