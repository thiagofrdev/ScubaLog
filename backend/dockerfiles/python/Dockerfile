FROM python:3.12-slim

WORKDIR /services

COPY requirements.txt /services/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

ENV PYTHONPATH=/services

RUN adduser --disabled-password --gecos "" services
USER services
