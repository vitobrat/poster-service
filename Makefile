-include checks/Makefile
.PHONY: *


APP_PORT := 80
DOCKER_IMAGE := test-app
DOCKER_TAG:= latest
DOCKER_PATH:= ./docker

run_app:
	python -m uvicorn app:create_app --host='0.0.0.0' --port=$(APP_PORT)

install:
	pip install -r requirements.txt
	pip install -r requirements.dev.txt	

download_weights:
	wget -O weights/genres.onnx "https://www.dropbox.com/scl/fi/q6of60wo5mvi7gj1ex7ds/genres.onnx?rlkey=4yerb41kijm4c99a7qlpq8n81&st=54bia5ww&raw=1" 
	wget -O weights/rotate.onnx "https://www.dropbox.com/scl/fi/mes5r8t1ya09huj6hczsf/rotate.onnx?rlkey=45l3x9oigqwluxijwxnu163zs&st=t8w81vsl&raw=1"

run_unit_tests:
	PYTHONPATH=. pytest tests/unit/

run_integration_tests:
	PYTHONPATH=. pytest tests/integration/

run_all_tests:
	make run_unit_tests
	make run_integration_tests

generate_coverage_report:
	PYTHONPATH=. pytest --cov=src --cov-report html  tests/

lint:
	flake8 src/

build.dev:
	docker build -f ${DOCKER_PATH}/Dockerfile -t ${DOCKER_IMAGE}:${DOCKER_TAG}-dev --target dev .

build.prod:
	docker build -f ${DOCKER_PATH}/Dockerfile -t ${DOCKER_IMAGE}:${DOCKER_TAG} --target prod .

build: build.prod build.dev

docker.run-tests: build.dev
	@echo ${YELLOW}"Run all tests in docker"${NC}
	@docker run -it --rm ${DOCKER_IMAGE}:${DOCKER_TAG}-dev make run_all_tests  || (echo ${RED}FAIL${NC} && exit 1)

docker.run-lint: build.dev
	@echo ${YELLOW}"Run linters in docker"${NC}
	@docker run -it --rm ${DOCKER_IMAGE}:${DOCKER_TAG}-dev make lint || (echo ${RED}FAIL${NC} && exit 1)

deploy: 
	docker-compose -f ${DOCKER_PATH}/docker-compose.yaml up -d
