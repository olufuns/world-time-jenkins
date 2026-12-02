FROM node:22-bookworm-slim
WORKDIR /app
COPY --chown=node:node . .
USER node
EXPOSE 8080
ENV PORT=8080
CMD ["node", "server.mjs"]
