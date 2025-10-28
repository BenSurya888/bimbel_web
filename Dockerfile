FROM python:3.14-slim-bookworm

#set environment variables
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONPATH=/app

#set work directory
WORKDIR /app

#install dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential &&\
    apt-get clean &&\
    rm -rf /var/lib/apt/lists/*

#install UV & dependencies
COPY --from=ghcr.io/astral-sh/uv:0.9.3 /uv /uvx /bin/

RUN --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --all-groups

#copy project
COPY . .

#directories for static 
RUN mkdir -p /app/staticfiles media

#Collect static files
# RUN uv run python manage.py collectstatic --noinput

#expose port
EXPOSE 8000
