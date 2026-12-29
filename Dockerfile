
# Use Ubuntu as the base image
FROM ubuntu:22.04

# Set working directory
WORKDIR /app

# Install application dependencies
RUN apt-get update && apt-get install -y \
    bash \
    fortune-mod \
    cowsay \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Copy application script
COPY wisecow.sh .

# Give execution permission
RUN chmod +x wisecow.sh

# Add cowsay to PATH
ENV PATH="/usr/games:${PATH}"

# Application port
EXPOSE 4499

# Start the application
CMD ["./wisecow.sh"]
