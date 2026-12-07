docker rm -f me-webhook-integracao 2> /dev/null || true
docker rmi -f iq/me-webhook-integracao:latest 2> /dev/null || true
docker build -t iq/me-webhook-integracao:latest .
docker run -dit --name me-webhook-integracao -p 8084:8084 --restart unless-stopped iq/me-webhook-integracao:latest