# Check if venv exists
if (-not (Test-Path "venv")) {
    Write-Host "Creating virtual environment..."
    python -m venv venv
}

# Activate venv
Write-Host "Activating virtual environment..."
.\venv\Scripts\activate

# Install dependencies
Write-Host "Installing dependencies..."
pip install -r requirements.txt

# Check if .env exists
if (-not (Test-Path ".env")) {
    Write-Host "WARNING: .env file not found! Please create one based on the instructions in README.md."
    exit
}

# Run migrations
Write-Host "Running database migrations..."
alembic upgrade head

# Start server
Write-Host "Starting server..."
uvicorn app.main:app --reload --host 0.0.0.0
