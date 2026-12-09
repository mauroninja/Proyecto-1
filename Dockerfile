# Contenedor 1: aplicacion Node.js (Express)
FROM node:20-alpine

WORKDIR /usr/src/app

# Primero las dependencias, para aprovechar la cache de Docker
COPY package*.json ./
RUN npm install --omit=dev

COPY app.js ./

ENV PORT=3000
EXPOSE 3000

# Docker marca el contenedor como "healthy" cuando /health responde
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "app.js"]
