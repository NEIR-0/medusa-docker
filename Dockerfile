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