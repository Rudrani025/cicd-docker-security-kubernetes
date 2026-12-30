


FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*


COPY requirements.txt .

RUN python -m pip install --no-cache-dir --upgrade pip "setuptools>=78.1.1" "wheel>=0.46.2" "jaraco.context>=6.1.0" \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip uninstall -y pip

COPY app.py .

EXPOSE 5000

CMD ["python", "app.py"]
