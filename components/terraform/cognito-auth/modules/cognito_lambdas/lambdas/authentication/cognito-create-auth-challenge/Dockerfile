# -------------------------------------------------------------------- build ---
FROM node:20-slim as build

WORKDIR /opt/app
COPY package*.json ./
RUN npm install --production

COPY . .

# ------------------------------------------------------------------ package ---
FROM alpine:latest as package

WORKDIR /opt/app
COPY --from=build /opt/app .

RUN apk add zip \
    && zip -r /tmp/package.zip .
