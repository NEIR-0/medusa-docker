#!/bin/sh

# Run database migrations
npx medusa db:migrate

# Start medusa dev server
npm run start