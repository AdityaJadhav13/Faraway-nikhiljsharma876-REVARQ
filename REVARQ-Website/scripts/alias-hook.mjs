/**
 * Resolves the project's "@/" path alias (and extensionless TS specifiers) for
 * plain `node`, so verification scripts can import application modules directly
 * without a bundler or a test framework.
 */
import { registerHooks } from "node:module";
import { existsSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = pathToFileURL(`${process.cwd()}/`).href;

const withExtension = (url) => {
  if (/\.(ts|tsx|mts|js|mjs|json)$/.test(url)) return url;
  for (const ext of [".ts", ".tsx", "/index.ts"]) {
    if (existsSync(fileURLToPath(url + ext))) return url + ext;
  }
  return url;
};

registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier.startsWith("@/")) {
      return nextResolve(withExtension(new URL(specifier.slice(2), root).href), context);
    }
    if ((specifier.startsWith("./") || specifier.startsWith("../")) && context.parentURL) {
      const resolved = new URL(specifier, context.parentURL).href;
      const fixed = withExtension(resolved);
      if (fixed !== resolved) return nextResolve(fixed, context);
    }
    return nextResolve(specifier, context);
  },
});
