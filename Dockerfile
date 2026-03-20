FROM node:20-alpine

WORKDIR /app

COPY app/package*.json ./

RUN npm install --production

COPY app .

RUN addgroup -S serviceGroup && adduser -S serviceUser -G serviceGroup

USER serviceUser

EXPOSE 8080

CMD ["node", "server.js"]
