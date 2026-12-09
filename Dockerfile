FROM node:26-alpine AS build
WORKDIR /opt/app
COPY package*.json ./
RUN npm ci
COPY . ./
RUN npm run build

FROM node:26-alpine AS run
WORKDIR /opt/app
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts
COPY --chown=node:node --from=build /opt/app/dist ./dist
COPY --chown=node:node . ./
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
RUN find /opt/app -type f \( \
  -name "package-lock.json" -o \
  -name "Gemfile.lock" -o \
  -name "npm-shrinkwrap.json" -o \
  -name "yarn.lock" -o \
  -name "pnpm-lock.yaml" \
\) -delete
EXPOSE 3003
USER node
CMD ["node", "server.js", "3003"]
