FROM node:20-alpine

WORKDIR /App

COPY package*.json ./

RUN npm install --production

COPY . .

RUN addgroup -S serviceGroup && adduser -S serviceUser -G serviceGroup

USER serviceUser

EXPOSE 8080

CMD ["node", "server.js"]

