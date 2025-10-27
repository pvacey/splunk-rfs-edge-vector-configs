# Use the latest LTS (Long-Term Support) version of Ubuntu as the base image
FROM ubuntu:latest

# Set environment variable to suppress interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# 1. Update package lists and install curl and tar
#    && rm -rf /var/lib/apt/lists/* is used to clean up the package cache 
#    and keep the final image size small.
RUN apt-get update && \
    apt-get install -y curl tar && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 2. Copy the installation script into the container's working directory
#    It's assumed your 'install' script is in the same directory as this Dockerfile.
COPY install.sh /usr/local/bin/install.sh

# 3. Make the script executable
RUN chmod +x /usr/local/bin/install.sh

EXPOSE 8088

# 4. Define the command to run when the container starts
#    This executes your installation script. The use of 'CMD' here is appropriate 
#    if this is the primary purpose of the container.
CMD ["bash", "/usr/local/bin/install.sh"]
