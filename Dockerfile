FROM ghcr.io/cirruslabs/flutter:stable AS frontend-build
WORKDIR /workspace/frontend
COPY frontend/pubspec.yaml frontend/pubspec.lock ./
RUN flutter pub get
COPY frontend/ ./
RUN flutter build web --release

FROM python:3.11-slim
WORKDIR /workspace
COPY backend/requirements.txt ./backend/requirements.txt
RUN pip install --no-cache-dir -r backend/requirements.txt
COPY backend/ ./backend/
COPY --from=frontend-build /workspace/frontend/build/web ./frontend/build/web
ENV PORT=10000
EXPOSE 10000
CMD ["sh", "-c", "cd backend && gunicorn --bind 0.0.0.0:${PORT:-10000} app:app"]
