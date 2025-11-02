FROM alpine as model_weights
WORKDIR /app
RUN apk --no-cache update && apk --no-cache add wget make
COPY Makefile .
RUN mkdir ./weights
RUN make download_weights

FROM python:3.10-slim as base
WORKDIR /app
RUN apt update \
    && apt install -y curl ffmpeg libsm6 libxext6 make \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY ./config /app/config
COPY ./src /app/src
COPY app.py /app/

FROM base as prod
CMD [ "uvicorn", "app:create_app", "--host", "0.0.0.0", "--port", "80"]

FROM base as dev 
COPY requirements.dev.txt .
RUN pip install --no-cache-dir -r requirements.dev.txt
COPY tests /app/tests
COPY setup.cfg Makefile /app/
CMD [ "uvicorn", "app:create_app", "--host", "0.0.0.0", "--port", "80"]