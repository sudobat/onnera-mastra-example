import { MCPClient } from '@mastra/mcp';

const dbhubMcpUrl =
  process.env.DBHUB_MCP_URL ?? 'http://localhost:8080/mcp';

export const wikijsDbhubMcp = new MCPClient({
  id: 'wikijs-dbhub',
  servers: {
    wikijs: {
      url: new URL(dbhubMcpUrl),
      timeout: 30_000,
    },
  },
  timeout: 30_000,
});

export async function getWikijsDbhubTools() {
  return wikijsDbhubMcp.listTools();
}
