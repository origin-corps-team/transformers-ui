#!/usr/bin/env node
// `npx @origin-corps-team/transformers-chat` and `transformers-chat`, see cli/server.js
import { main } from '../cli/server.js';

await main(process.argv.slice(2));
