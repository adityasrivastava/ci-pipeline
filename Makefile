# Optional shortcuts — all delegate to pipeline.sh
.PHONY: help setup start start-jenkins start-apps validate onboard jenkins-up jenkins-down jenkins-clean jenkins-logs sample-run sample-stop test-unit test-e2e test-integration pipeline-dry-run demo demo-quick clean reset teardown teardown-apps

help:
	@./pipeline.sh help

setup:
	@./pipeline.sh setup

start:
	@./pipeline.sh start

start-jenkins:
	@./pipeline.sh start jenkins

start-apps:
	@./pipeline.sh start apps

validate:
	@./pipeline.sh validate

onboard:
	@./pipeline.sh onboard $(NAME)

jenkins-up:
	@./pipeline.sh jenkins up

jenkins-down:
	@./pipeline.sh jenkins down

jenkins-clean:
	@./pipeline.sh jenkins clean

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

clean:
	@./pipeline.sh clean

reset:
	@./pipeline.sh reset

teardown:
	@./pipeline.sh teardown

teardown-apps:
	@./pipeline.sh teardown apps
