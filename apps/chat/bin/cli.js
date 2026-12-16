#!/usr/bin/env node
// `npx @origin-corps-team/transformers-ui-app` and `@origin-corps-team/transformers-ui-cli`, see cli/server.js
import { main } from '../cli/server.js';

await main(process.argv.slice(2));
