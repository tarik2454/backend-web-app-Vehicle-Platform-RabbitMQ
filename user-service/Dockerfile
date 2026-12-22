FROM node:22-alpine AS development
WORKDIR /app
COPY package*.json ./
RUN HUSKY=0 npm ci --include=dev --legacy-peer-deps --no-audit --no-fund
COPY tsconfig*.json nest-cli.json drizzle.config.ts ./
COPY drizzle ./drizzle
COPY src ./src

FROM development AS production
RUN npm run build
COPY entrypoint.sh ./
ENV NODE_ENV=production
USER node
EXPOSE 4001
CMD ["sh", "./entrypoint.sh"]
