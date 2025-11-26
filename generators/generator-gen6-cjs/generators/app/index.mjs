// generators/app/index.mjs
import mod from './index.js';

// If the CJS file exports a .default itself, prefer it; otherwise use mod directly.
// This guards against a few odd shapes.
const gen = (mod && mod.default) ? mod.default : mod;
export default gen;
