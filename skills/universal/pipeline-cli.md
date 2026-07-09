# Pipeline CLI

> **Canonical reference:** [docs/COMMANDS.md](../../docs/COMMANDS.md)

Primary entry point: `./pipeline.sh`

## Onboarding commands

```bash
./pipeline.sh onboard <name> [--from-template] [--seed] [--build]
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

## Setup and start

```bash
./pipeline.sh setup              # first-time: copy .env, Jenkins, seed demo job
./pipeline.sh start              # restart Jenkins + seed demo job
./pipeline.sh start apps         # demo/onboarded app only
./pipeline.sh start sample       # polyglot sample stack
./pipeline.sh jenkins up
./pipeline.sh jenkins existing
```
