# Optional shortcuts — all delegate to pipeline.sh
.PHONY: help setup validate jenkins-up jenkins-down jenkins-logs sample-run sample-stop test-unit test-e2e test-integration pipeline-dry-run demo demo-quick

help:
	@./pipeline.sh help

setup:
	@./pipeline.sh setup

validate:
	@./pipeline.sh validate

jenkins-up:
	@./pipeline.sh jenkins up

jenkins-down:
	@./pipeline.sh jenkins down

jenkins-logs:
	@./pipeline.sh jenkins logs

sample-run:
	@./pipeline.sh sample run

sample-stop:
	@./pipeline.sh sample stop

test-unit:
	@./pipeline.sh test unit

test-e2e:
	@./pipeline.sh test e2e

test-integration:
	@./pipeline.sh test integration

pipeline-dry-run:
	@./pipeline.sh pipeline dry-run

demo:
	@./pipeline.sh demo

demo-quick:
	@./pipeline.sh demo --quick
