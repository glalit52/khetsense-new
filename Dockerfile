# Production Dockerfile for KhetiSense (AWS Ready — single-container complete run)
FROM node:22-alpine AS runner

# Install su-exec so the entrypoint can fix mounted volume permissions and drop to non-root node user
RUN apk add --no-cache su-exec

# Set production environment
ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0
ENV DATA_DIR=/app/data

WORKDIR /app

# Install production dependencies only using package-lock.json
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source, static assets, environment config, and seed/runtime data
COPY server.js ./
COPY public/ ./public/
COPY src/ ./src/
COPY .env ./.env
COPY .env.example ./.env.example
COPY data/ ./data-seed/
COPY data/ ./data/
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Ensure entrypoint is executable and app files belong to node user
RUN chmod +x /usr/local/bin/docker-entrypoint.sh && chown -R node:node /app

# Expose HTTP port
EXPOSE 3000

# Health check using built-in Node 22 fetch (supports custom PORT overrides)
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/health').then(r => r.ok ? process.exit(0) : process.exit(1)).catch(() => process.exit(1))"

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["node", "server.js"]
