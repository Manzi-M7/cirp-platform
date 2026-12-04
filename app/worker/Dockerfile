# Base image: Python 3.13 slim (official image via the AWS public mirror)
FROM public.ecr.aws/docker/library/python:3.13-slim

# Image metadata
LABEL org.opencontainers.image.title="cirp-worker" \
      org.opencontainers.image.description="CIRP grouping worker placeholder for 602AZ infrastructure testing" \
      org.opencontainers.image.authors="Manzi Mupende"

# Run as an unprivileged user (least privilege)
USER nobody

# Placeholder: stay running until the real worker code replaces this
CMD ["sleep", "infinity"]
