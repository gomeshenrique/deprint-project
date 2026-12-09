# Multi-stage build otimizado para Next.js 15 com standalone output
# Base image com versão específica para reprodutibilidade
FROM node:22-alpine3.19 AS base

# Instalar dependências do sistema apenas uma vez
RUN apk add --no-cache libc6-compat

# corepack 0.34.6 é a última linha que ainda roda no Node 22.12 desta imagem
# (0.35+ exige Node ^22.22.2) e já inclui as chaves de assinatura atualizadas.
# pnpm fica na 9.15.9, a mesma do mise.toml e do lockfileVersion 9.0.
# pnpm 11+ ignora "pnpm.overrides" no package.json; com pnpm@latest (12.x)
# o install --frozen-lockfile falha com ERR_PNPM_LOCKFILE_CONFIG_MISMATCH.
RUN npm install -g corepack@0.34.6 && \
    corepack enable && \
    corepack prepare pnpm@9.15.9 --activate

# Stage 1: Builder
FROM base AS builder

WORKDIR /app

# Copiar arquivos de dependências primeiro (melhor cache)
COPY package.json pnpm-lock.yaml ./

# Instalar todas as dependências (incluindo devDependencies para build)
RUN pnpm install --frozen-lockfile

# Copiar código fonte
COPY . .

# Build da aplicação
RUN pnpm run build

# Stage 2: Runner (imagem final otimizada)
FROM base AS runner

WORKDIR /app

# Criar usuário não-root para segurança
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

# Variáveis de ambiente
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

# Copiar apenas os arquivos necessários do standalone output
# O Next.js standalone já inclui apenas as dependências de produção
COPY --from=builder --chown=nextjs:nodejs /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Mudar para usuário não-root
USER nextjs

# Expor porta
EXPOSE 3000

# Variável de ambiente para porta
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Healthcheck para monitoramento (verifica se o servidor responde)
# Nota: Para um healthcheck mais robusto, considere criar uma rota /api/health no Next.js
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/', (r) => {process.exit(r.statusCode >= 200 && r.statusCode < 500 ? 0 : 1)}).on('error', () => process.exit(1))"

# Usar node diretamente (mais eficiente que npm/pnpm)
CMD ["node", "server.js"]

