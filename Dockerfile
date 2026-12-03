FROM node:24-alpine AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"

FROM base AS build
WORKDIR /app
COPY . /app

RUN corepack enable
RUN apk add --no-cache python3 alpine-sdk git

# Create Git metadata if the host omits .git
RUN if [ ! -d /app/.git ]; then \
    git -C /app init -b main && \
    git -C /app config user.name "ASHRAF DOWNLOADER" && \
    git -C /app config user.email "ashraf-downloader@users.noreply.github.com" && \
    git -C /app remote add origin https://github.com/gfahtmhfjv290-a11y/ashraf-downloader-cobalt.git && \
    git -C /app add -A && \
    git -C /app commit -m "Build snapshot"; \
    fi

RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    pnpm install --prod --frozen-lockfile

RUN pnpm deploy --filter=@imput/cobalt-api --prod /prod/api

FROM base AS api
WORKDIR /app

COPY --from=build --chown=node:node /prod/api /app
COPY --from=build --chown=node:node /app/.git /app/.git

USER node

EXPOSE 9000
CMD [ "node", "src/cobalt" ]
