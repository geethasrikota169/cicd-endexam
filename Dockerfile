# Stage 1 — build the app with Node
FROM node:18-alpine AS build
WORKDIR /app

# Copy only package files first for better cache
COPY package*.json ./
# If you use pnpm/yarn, change accordingly
RUN npm ci --silent

# Copy source and build
COPY . .
RUN npm run build

# Stage 2 — serve with nginx
FROM nginx:stable-alpine
# remove default html
RUN rm -rf /usr/share/nginx/html/*

# copy built files from build stage (Vite outputs to dist)
COPY --from=build /app/dist /usr/share/nginx/html

# copy nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# copy entrypoint for runtime env injection
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

# healthcheck (optional)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
  CMD wget --no-verbose --tries=1 --spider http://localhost/ || exit 1

# Run entrypoint which injects runtime env then starts nginx
ENTRYPOINT ["/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
