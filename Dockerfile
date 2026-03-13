# Name this stage "deps"
FROM node:20-alpine AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Copy ONLY package files to leverage Docker layer caching
COPY package.json package-lock.json* ./

# Install dependencies cleanly
RUN npm ci

# Name this stage "builder"
FROM node:20-alpine AS builder    
WORKDIR /app

# Pull in the node_modules from the 'deps' stage
COPY --from=deps /app/node_modules ./node_modules

# Copy the rest of your application code
COPY . .

# BEST PRACTICE: Disable Next.js data collection to speed up the build
ENV NEXT_TELEMETRY_DISABLED=1

# GOTCHA FIX: Provide a dummy variable so the build doesn't crash 
# when Next.js tries to pre-render the MongoDB page
ARG MONGODB_URI="mongodb://dummy"
ENV MONGODB_URI=$MONGODB_URI

# Build the Next.js application
RUN npm run build

# Name this stage "runner"
FROM node:20-alpine AS runner
WORKDIR /app

# Set the environment to production
ENV NODE_ENV=production

# SECURITY BEST PRACTICE: Create a non-root user
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Copy ONLY the necessary files from the 'builder' stage
COPY --from=builder /app/public ./public

# Set the correct permissions for the standalone build
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Copy the optimized standalone build and static files
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Switch to the restricted user
USER nextjs

# Expose the port your app runs on
EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Start the standalone server
CMD ["node", "server.js"]