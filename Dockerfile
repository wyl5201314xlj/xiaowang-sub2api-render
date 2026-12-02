FROM weishaw/sub2api:latest

USER root

# Install lightweight Redis server/cli for single-container Render deployment
RUN apk add --no-cache redis

COPY render-entrypoint.sh /app/render-entrypoint.sh
RUN sed -i 's/\r$//' /app/render-entrypoint.sh && chmod +x /app/render-entrypoint.sh

EXPOSE 10000

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD wget -q -T 5 -O /dev/null http://127.0.0.1:${PORT:-10000}/health || exit 1

ENTRYPOINT ["/app/render-entrypoint.sh"]
