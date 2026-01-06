FROM rocm/dev-ubuntu-24.04:7.0-complete

# Set working directory
WORKDIR /workspace

RUN apt-get update && apt-get install git cmake libcurlpp-dev -y

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Keep container running
ENTRYPOINT ["/entrypoint.sh"]
