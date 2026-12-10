PYTHON ?= python3

.PHONY: help install test demo run start deploy doc view precommit clean

help:
	@echo "Available targets: install, test, demo, run, start, deploy, doc, view, precommit, clean"

install:
	$(PYTHON) -m pip install -e .

test:
	PYTHONPATH=src $(PYTHON) -m unittest discover -s src/sports/tests -v

demo:
	PYTHONPATH=src $(PYTHON) -m sports import-nba
	PYTHONPATH=src $(PYTHON) -m sports model-summary --team CHI --threshold 100

run:
	PYTHONPATH=src $(PYTHON) -m sports serve --host 127.0.0.1 --port 8000

start: run

deploy: install test demo doc

doc:
	mkdocs build

view:
	mkdocs serve

precommit:
	@! git grep -E '(BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,})' -- . ':!Makefile'
	@echo "Precommit secret scan passed."

clean:
	rm -rf build dist site *.egg-info src/*.egg-info
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
