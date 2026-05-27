# ── Stage 1: Build React client ───────────────────────────────────────────────
FROM node:20-alpine AS client-build
WORKDIR /app
COPY client/package*.json ./client/
RUN npm ci --prefix client
COPY client/ ./client/
RUN npm run build --prefix client

# ── Stage 2: Compile TypeScript server + generate Prisma client ───────────────
FROM node:20-alpine AS server-build
WORKDIR /app
COPY server/package*.json ./server/
RUN npm ci --prefix server
COPY server/ ./server/
RUN npm run prisma:generate --prefix server
RUN npm run build --prefix server

# ── Stage 3: Production image ─────────────────────────────────────────────────
FROM node:20-alpine
WORKDIR /app

# Server: compiled JS + dependencies + Prisma schema (needed for migrate deploy)
COPY --from=server-build /app/server/dist         ./server/dist
COPY --from=server-build /app/server/node_modules ./server/node_modules
COPY --from=server-build /app/server/prisma       ./server/prisma
COPY --from=server-build /app/server/package.json ./server/package.json

# Client: built static files (served by Express in production)
COPY --from=client-build /app/client/dist ./client/dist

ENV NODE_ENV=production
EXPOSE 4000

WORKDIR /app/server

# Run DB migrations then start the server
CMD ["sh", "-c", "node_modules/.bin/prisma migrate deploy && node dist/index.js"]
