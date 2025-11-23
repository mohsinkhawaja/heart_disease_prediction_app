# Backend Setup and Run Instructions

This directory contains the FastAPI backend for the Heart Disease Prediction App.

## Prerequisites

- Python 3.8+
- PostgreSQL
- Virtual environment (recommended)

## Setup

1.  **Create a virtual environment:**

    ```bash
    python -m venv venv
    ```

2.  **Activate the virtual environment:**

    -   **Windows:**
        ```bash
        .\venv\Scripts\activate
        ```
    -   **macOS/Linux:**
        ```bash
        source venv/bin/activate
        ```

3.  **Install dependencies:**

    ```bash
    pip install -r requirements.txt
    ```

4.  **Configure Environment Variables:**

    Create a `.env` file in the `backend` directory with the following variables:

    ```env
    DATABASE_URL=postgresql://user:password@localhost:5432/dbname
    SECRET_KEY=your_secret_key
    ALGORITHM=HS256
    ACCESS_TOKEN_EXPIRE_MINUTES=30
    ```

    *Replace `user`, `password`, `localhost`, `dbname`, and `your_secret_key` with your actual values.*

5.  **Run Database Migrations:**

    ```bash
    alembic upgrade head
    ```

## Running the Server

To start the backend server, run:

```bash
uvicorn app.main:app --reload
```

The server will start at `http://127.0.0.1:8000`.

## API Documentation

Once the server is running, you can access the API documentation at:

-   Swagger UI: `http://127.0.0.1:8000/docs`
-   ReDoc: `http://127.0.0.1:8000/redoc`
