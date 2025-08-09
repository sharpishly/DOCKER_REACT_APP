# Stage 1: Build the React application
# We start with a base image that has Node.js and npm to build the app.
# Using 'alpine' images keeps the final container size small.
FROM node:18-alpine AS build

# Set the working directory for the application inside the container.
WORKDIR /app

# Copy the package.json and package-lock.json files.
# This step is done separately to take advantage of Docker's layer caching.
# If these files don't change, 'npm install' won't be re-run, speeding up subsequent builds.
COPY package*.json ./

# Install the dependencies.
RUN npm install

# Copy all the remaining files into the container's working directory.
COPY . .

# Build the application for production.
# This command assumes your 'package.json' has a 'build' script.
RUN npm run build

# Stage 2: Serve the application with Nginx
# We start with a new, very light-weight Nginx image.
FROM nginx:stable-alpine

# Copy the static build output from the 'build' stage into the Nginx public directory.
# The `nginx:stable-alpine` image serves files from `/usr/share/nginx/html` by default.
COPY --from=build /app/build /usr/share/nginx/html

# Expose port 80 to the outside world, which is the default for web traffic.
EXPOSE 80

# Start Nginx in the foreground.
# The default `CMD` for this Nginx image works fine.
# This ensures that Nginx stays running and doesn't exit immediately.
CMD ["nginx", "-g", "daemon off;"]
