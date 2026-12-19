# infracost-multi-project

Infracost example: `pulse-dev` / `pulse-prod` share `stacks/pulse/`; the autovars are `pg`, `aca`, and `diff` (`diff.enabled` defaults to `false` → worker ACA + Redis).

## Run

```bash
report_dir=$(mktemp -d)
infracost scan --json > "$report_dir/baseline.json"
# Edit the dev or prod terraform.auto.tfvars under stacks/pulse/config.
infracost scan --json > "$report_dir/current.json"
infracost inspect --file "$report_dir/baseline.json" --summary
infracost inspect --file "$report_dir/current.json" --summary
```

## Sample diffs (measured locally; prices drift)

**dev only** — `diff.enabled = true`, prod untouched:

```text
pulse-dev   +worker +redis(Basic_C0)     +$44  ($254 → $298)
pulse-prod  —                            $0
total +$44
```

**prod scale-up + diff on** (`pg` D4→D8, bigger `aca` replicas/CPU, `diff` on Standard C1; baseline is the pre-scale scan):

```text
pulse-prod  ~api ~pg  +worker +redis     +$1,106  ($568 → $1,674)
pulse-dev   (if diff.enabled too)        +$44
total ≈ +$1,150  ($822 → $1,972)
```

| Exercise | Autovar to change |
|----------|-------------------|
| Small delta, dev only | dev: `diff.enabled = true` |
| Scale-up | `pg.sku`, `aca.*` (prod already runs one tier above dev) |
| Large delta | prod scale-up + `diff.enabled = true` |

Compare the same project in both summaries to find its monthly cost change.
