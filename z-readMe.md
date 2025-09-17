1. git clone https://github.com/medusajs/medusa-starter-default.git --depth=1 my-medusa-store
2. cd my-medusa-store
3. buat file docker-compose.yml, copas ae:
services:
  postgres:
    image: postgres:15-alpine
    container_name: medusa_postgres
    restart: unless-stopped
    environment:
      POSTGRES_DB: medusa-store
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - medusa_network

  redis:
    image: redis:7-alpine
    container_name: medusa_redis
    restart: unless-stopped
    ports:
      - "6379:6379"
    networks:
      - medusa_network

  medusa:
    build: .
    container_name: medusa_backend
    restart: unless-stopped
    depends_on:
      - postgres
      - redis
    ports:
      - "9000:9000"
    environment:
      - NODE_ENV=development
      - DATABASE_URL=postgres://postgres:postgres@postgres:5432/medusa-store
      - REDIS_URL=redis://redis:6379
    env_file:
      - .env
    volumes:
      - .:/app
      - /app/node_modules
    networks:
      - medusa_network

volumes:
  postgres_data:

networks:
  medusa_network:
    driver: bridge

4. Buat Dockerfile, copas:
# Gunakan Node versi 20
FROM node:20-alpine

# Set working directory
WORKDIR /server

# Copy package.json dan lockfile dulu supaya cache build lebih efisien
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy semua source code
COPY . .

# Expose port Medusa (default 9000)
EXPOSE 9000

# Tambahkan start script untuk migrate + run
COPY start.sh /server/start.sh
RUN chmod +x /server/start.sh

# Command default
CMD ["./start.sh"]

5. buat file start.sh:
#!/bin/sh

# Run database migrations
npx medusa db:migrate

# Start medusa dev server
npm run start

6. Setup ssl di file medusa-config.ts biar ga ada error ssl:
projectConfig: {
  // ...
  databaseDriverOptions: {
    ssl: false,
    sslmode: "disable",
  },
7. copy past env tamplte dan databaseUrl
```js
DATABASE_URL=postgres://<username>:<password>@localhost/<database-name>
```
8. docker compose up --build -d
9. Kalo udah berhasil build, nanti diminta email password. Darisitu buat admin user sendiri di lokal pake docker(Run commandnya lewat git bash), commandnya:
docker compose run --rm medusa \
  npx medusa user -e admin@mail.com -p admin
9. cek docker nanti ada log urlnya, buka deh
10. Login berhasil
11. ngerjain
12. Nunggu gajian

# URL:
base url:
admin:
http://localhost:9000/app/categories

db:
http://localhost:5050/login?next=/


# COMMAND
build:
docker compose up --build -d

down:
docker compose down

up:
docker compose up

up-down:
docker compose down ; docker compose up

# SETUP PGADMIN
1. server -> click kana -> register -> register server
2. (general) Name = same as compose
3. hostname/address = same as compose
4. username = same as compose
5. password = same as compose
6. DONE, go to db -> schemes -> tables -> click kanan -> View/Edit data