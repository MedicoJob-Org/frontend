# Stage 1: Build
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

# Stage 2: Run
FROM nginx:alpine
# Set up non-root user for Nginx
RUN touch /var/run/nginx.pid && \
    chown -R nginx:nginx /var/run/nginx.pid /var/cache/nginx /var/log/nginx /usr/share/nginx/html

USER nginx

COPY --from=builder /app/build /usr/share/nginx/html
# Default Nginx config serves on 80, but as non-root we might need to change it or keep it if it works in K8s
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
