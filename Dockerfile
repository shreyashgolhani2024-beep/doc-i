# Use Python 3.12 slim image as the base
FROM python:3.12-slim

# Set the working directory to /app/backend to match the structure
WORKDIR /app/backend

# Install system dependencies (if any are needed by python packages)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy the requirements file first to leverage Docker cache
COPY backend/requirements.txt .

# Install dependencies (using CPU-only torch to save space, exactly like render.yaml)
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu && \
    pip install --no-cache-dir -r requirements.txt

# Copy the rest of the backend source code
COPY backend/ .

# Run the training script to generate the NER model during the build process
RUN python -m scripts.train_ner

# Hugging Face Spaces exposes port 7860
EXPOSE 7860

# Command to run the application on port 7860
CMD ["uvicorn", "app.api.main:app", "--host", "0.0.0.0", "--port", "7860"]
