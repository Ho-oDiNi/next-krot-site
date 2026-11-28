
# syntax=docker/dockerfile:1.7

FROM node:25-slim AS base

ENV NEXT_TELEMETRY_DISABLED=1
ENV PNPM_HOME=/usr/local/share/pnpm
ENV PATH=${PNPM_HOME}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

RUN rm -f /usr/local/bin/yarn /usr/local/bin/yarnpkg \
    && npm i -g corepack \
    && corepack enable \
    && corepack prepare pnpm@10.6.5 --activate

WORKDIR /app

# Установка зависимостей
FROM base AS deps

COPY package.json pnpm-lock.yaml* pnpm-workspace.yaml* ./

RUN pnpm install --frozen-lockfile --ignore-scripts

COPY . .

# Сборка приложения
FROM deps AS builder

ENV NEXT_DISABLE_FONT_DOWNLOADS=1
ENV DATABASE_URL="postgresql://placeholder:placeholder@localhost:5432/placeholder?schema=public"
ENV BUILD_TIME=1

RUN pnpm prisma generate

RUN pnpm build

# Зависимости для выполнения миграций
FROM base AS migration-deps

COPY package.json pnpm-lock.yaml* pnpm-workspace.yaml* ./

RUN pnpm install --prod --frozen-lockfile --ignore-scripts

COPY prisma ./prisma
COPY prisma.config.ts ./

# Production
FROM base AS runner

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

WORKDIR /app

COPY --from=builder /app/public ./public
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# Prisma CLI и миграции
COPY --from=migration-deps /app/node_modules /opt/migrations/node_modules
COPY --from=migration-deps /app/prisma /opt/migrations/prisma
COPY --from=migration-deps /app/prisma.config.ts /opt/migrations/prisma.config.ts
COPY --from=migration-deps /app/package.json /opt/migrations/package.json

COPY --from=builder --chmod=0755 /app/docker/entrypoint.sh /app/docker/entrypoint.sh

RUN sed -i 's/\r$//' /app/docker/entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/app/docker/entrypoint.sh"]

CMD ["node", "server.js"]
