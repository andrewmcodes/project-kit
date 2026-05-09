#!/usr/bin/env node
import { run } from "./index.js";

const code = run({ args: process.argv.slice(2) });
process.exit(code);
