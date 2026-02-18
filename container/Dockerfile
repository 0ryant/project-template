FROM oven/bun:latest
WORKDIR /app
COPY package.json ./
RUN bun install
COPY . .
RUN adduser --system --uid 1001 appuser && chown -R appuser /app
USER appuser
EXPOSE 8080
CMD ["bun", "src/index.ts"]