FROM node:24-alpine

# curl for in-container endpoint checks
RUN apk add --no-cache curl

WORKDIR /app

# Install deps first for better layer caching
COPY package*.json ./
RUN npm install

COPY server.js ./

EXPOSE 3000

USER node

CMD ["node", "server.js"]
