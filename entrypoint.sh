#!/bin/bash
# activate virtual environment
source /app/.venv/bin/activate
python manage.py collectstatic --noinput
gunicorn core.asgi:application -k uvicorn.workers.UvicornWorker -b 0.0.0.0 --log-level info