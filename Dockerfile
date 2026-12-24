# syntax=docker/dockerfile:1.7

# The static export is the same on every architecture, so only the Nginx stage is per-platform.
FROM --platform=$BUILDPLATFORM oven/bun:1.5.0-alpine AS builder
ENV NEXT_TELEMETRY_DISABLED=1
WORKDIR /app
RUN apk add --no-cache libc6-compat
COPY . .
ARG SITE_URL=http://localhost:3000
ENV SITE_URL=${SITE_URL}
# node_modules never becomes a layer: writing it to disk takes longer than installing it.
RUN --mount=type=cache,id=portfolio-bun-cache,target=/root/.bun/install/cache \
  --mount=type=cache,id=portfolio-next-cache,target=/app/.next/cache \
  bun ci && bun run build && rm -rf node_modules

# The publish job replaces this stage with its own export: --build-context site=out.
FROM scratch AS site
COPY --from=builder /app/out /

FROM nginx:alpine AS runner
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=site / /usr/share/nginx/html

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["wget", "--quiet", "-O", "/dev/null", "http://127.0.0.1:3000/"]
