# Shell Execution (Cursor)

> **Canonical reference:** [docs/COMMANDS.md](../../docs/COMMANDS.md)

Run CLI commands from the repository root via the **Shell** tool.

## Onboarding sequence

```bash
./pipeline.sh onboard <name> --from-template
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

## Start environment

```bash
./pipeline.sh setup              # first-time clone
./pipeline.sh start              # restart Jenkins + seed demo job
./pipeline.sh start apps
./pipeline.sh start sample
./pipeline.sh jenkins seed <name>
```

## Offboarding / job cleanup

```bash
./pipeline.sh jenkins remove <name>        # interactive
./pipeline.sh jenkins remove <name> --yes    # skip prompt
```

## Reset environment

```bash
./pipeline.sh clean
./pipeline.sh reset
./pipeline.sh reset --reset-env
```

## Debugging

```bash
./pipeline.sh jenkins logs
./pipeline.sh teardown apps
```

Use `required_permissions: ["all"]` when Docker socket access is needed.
