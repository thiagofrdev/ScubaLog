# Image shared by the four web services (dives, favorites, users, statistics).
# Each one still runs in its own container: docker-compose.yml only changes
# which file the container executes.
FROM python:3.12-slim

WORKDIR /services

COPY requirements.txt /services/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# The code is not copied: docker-compose mounts the "services" folder here.
# PYTHONPATH lets every service import database.py from /services.
ENV PYTHONPATH=/services

# Do not run the services as root
RUN adduser --disabled-password --gecos "" services
USER services
