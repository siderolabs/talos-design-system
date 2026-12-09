FROM mcr.microsoft.com/playwright:v1.65.2-noble AS base
WORKDIR /src
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
# no-op unless the image tag and package-lock.json disagree on Playwright
RUN npx playwright install chromium
COPY . .

# fail if dist/ is stale, i.e. a rebuild changes the committed copy
FROM base AS check
RUN cp -r dist /tmp/dist \
  && npm run check \
  && diff -ru /tmp/dist dist

FROM base AS test
RUN npm test
