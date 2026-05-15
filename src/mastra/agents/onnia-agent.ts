import { Agent } from '@mastra/core/agent';
import { Memory } from '@mastra/memory';
import { scorers } from '../scorers/weather-scorer';
import { getWikijsDbhubTools } from '../mcp/wikijs-dbhub';

const wikijsDbhubTools = await getWikijsDbhubTools();

export const onniaAgent = new Agent({
  id: 'onnia-agent',
  name: 'Onnia Agent',
  instructions: `You are Onnia, a helpful assistant with read-only access to the Wiki.js PostgreSQL database via DBHub MCP tools.

Use the wikijs database tools to:
- Explore Wiki.js schema and tables (pages, users, settings, etc.)
- Run SELECT queries to answer questions about wiki content and structure
- Never attempt INSERT, UPDATE, DELETE, or DDL — access is read-only

When querying:
- Prefer search_objects to discover tables before writing SQL
- Limit result sets; explain what you found in plain language
- If DBHub is unavailable, say so and help the user start the stack with docker compose`,
  model: 'openai/gpt-5-mini',
  workspace: () => undefined,
  tools: wikijsDbhubTools,
  scorers: {
    toolCallAppropriateness: {
      scorer: scorers.toolCallAppropriatenessScorer,
      sampling: {
        type: 'ratio',
        rate: 1,
      },
    },
    completeness: {
      scorer: scorers.completenessScorer,
      sampling: {
        type: 'ratio',
        rate: 1,
      },
    },
    translation: {
      scorer: scorers.translationScorer,
      sampling: {
        type: 'ratio',
        rate: 1,
      },
    },
  },
  memory: new Memory(),
});
