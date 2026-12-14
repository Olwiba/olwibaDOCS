FROM oven/bun:1 AS base
WORKDIR /app

# Install dependencies
FROM base AS deps
COPY package.json bun.lock* ./
# All @olwiba/* packages are on public npmjs - no auth needed.
# bunfig.toml (with the supply-chain cooldown) is intentionally NOT copied
# into this stage so lockfile-pinned versions install cleanly even if a
# pinned version was published in the cooldown window.
RUN bun install --frozen-lockfile

# Build
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN bun run web:build

# Production
FROM base AS runner
WORKDIR /app
ENV NODE_ENV=production

# Install curl for healthcheck
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/dist ./dist
# The HTML docs loader reads these source files for the Copy Page action.
COPY --from=builder /app/content/docs ./content/docs
COPY --from=builder /app/server.ts ./server.ts
# TanStack Start's generated SSR server can externalize framework internals
# from the build dependency graph. Keep the installed deps from the build
# stage so runtime imports such as h3-v2 resolve in production.
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json

# Exercise the built routes with the same files available as in production.
RUN bun -e '\
  const { default: app } = await import("./server.ts"); \
  for (const path of ["/docs", "/docs/components"]) { \
    const response = await app.fetch(new Request(`http://localhost${path}`)); \
    const html = await response.text(); \
    if (!response.ok || !html.includes("data-docs-variant=")) { \
      throw new Error(`Docs HTML smoke test failed for ${path}: HTTP ${response.status}`); \
    } \
  }'

EXPOSE 3000
CMD ["bun", "run", "start"]
