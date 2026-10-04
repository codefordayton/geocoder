FROM python:3.12-slim

WORKDIR /app

# Install runtime dependencies first for better layer caching.
COPY requirements-web.txt .
RUN pip install --no-cache-dir -r requirements-web.txt

# The parcel index is rebuilt from the County's live parcel layer by
# fetch_parcels.py and published as the `geocoder-data` release asset (~30 MB).
# Baking it in keeps the service stateless and read-only.
ADD https://github.com/codefordayton/geocoder/releases/download/geocoder-data/geocoder.db /app/geocoder.db

COPY app.py .

ENV PORT=8080
EXPOSE 8080

# Shell form so $PORT expands at runtime. Bind 0.0.0.0: Railway's public ingress
# reaches the container over IPv4, and binding "::" made uvicorn IPv6-only, which
# served private networking but 502'd every public request. Callers use the
# public URL (this service is public on purpose — other CfD projects use it).
CMD exec uvicorn app:app --host 0.0.0.0 --port ${PORT}
