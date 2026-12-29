FROM node:26.15.1-bookworm-slim AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY app/ ./app/
COPY lib/ ./lib/
COPY public/ ./public/
COPY proxy.js ./proxy.js
RUN npm test && npm run build

FROM node:26.15.1-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 ONEFLOCK_REVIEW_DATA=/var/lib/dfcci
RUN install -d -m 0700 -o node -g node /var/lib/dfcci
COPY --from=build --chown=node:node /app/package.json ./
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/.next ./.next
COPY --from=build --chown=node:node /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "node_modules/next/dist/bin/next", "start", "--hostname", "0.0.0.0", "--port", "3000"]
