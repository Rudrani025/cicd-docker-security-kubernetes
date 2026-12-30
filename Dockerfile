


FROM python:3.11-alpine

WORKDIR /app

RUN apk update && apk upgrade

COPY requirements.txt .

RUN python -m pip install --no-cache-dir --upgrade pip setuptools wheel jaraco.context \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip uninstall -y pip

COPY app.py .

EXPOSE 5000

CMD ["python", "app.py"]
