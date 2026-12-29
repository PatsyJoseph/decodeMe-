# DecodeMe

DecodeMe is a Flutter web app that recommends an ICT field and job from three answers. The Flask API and built web app are served from the same origin.

## Run locally

Create a Python environment and install the API requirements:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
cd backend
..\.venv\Scripts\python.exe app.py
```

In another terminal, start Flutter Web:

```powershell
cd frontend
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:5000
```

The API health check is `http://127.0.0.1:5000/health`.

## Deploy on Render

The root `render.yaml` deploys the repository through `Dockerfile`. The image builds the Flutter web release, installs the Python API dependencies, and runs the API and web app together. Push the repository to GitHub, then create a Render Blueprint from that repository. Render will build and publish the site at the service URL.

To build the same container locally, run `docker build -t decodeme .` and then `docker run --rm -p 10000:10000 decodeme`.
