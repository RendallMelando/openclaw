# -------------------------
# Build stage
# -------------------------
FROM node:20-bookworm AS builder

RUN npm install -g pnpm

WORKDIR /app

# Copy the entire repo (monorepo-safe)
COPY . .

# Install all workspace dependencies
RUN pnpm install --frozen-lockfile

# Build TypeScript
RUN pnpm run build


# -------------------------
# Runtime stage
# -------------------------
FROM node:20-bookworm AS runtime

WORKDIR /app

# Install Bun
RUN curl -fsSL https://bun.sh/install | bash
ENV PATH="/root/.bun/bin:${PATH}"

# Install pnpm for runtime rebuilds
RUN npm install -g pnpm

# Copy EVERYTHING needed for runtime
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json .
COPY --from=builder /app/openclaw.mjs .
COPY --from=builder /app/openclaw.json .
COPY --from=builder /app/scripts ./scripts

# Copy ALL tsconfig files (critical)
COPY --from=builder /app/tsconfig.json .
COPY --from=builder /app/tsconfig.* .

# Copy monorepo workspace folders (critical)
COPY --from=builder /app/packages ./packages
COPY --from=builder /app/extensions ./extensions
COPY --from=builder /app/skills ./skills
COPY --from=builder /app/vendor ./vendor
COPY --from=builder /app/ui ./ui
COPY --from=builder /app/apps ./apps
COPY --from=builder /app/src ./src

CMD ["node", "scripts/run-node.mjs", "gateway", "--port", "3000", "--allow-unconfigured", "--token", "dev", "--bind", "lan"]

