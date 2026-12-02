@{{instruct_agents_dir}}/AK_coding.md
@{{instruct_agents_dir}}/DL_project.md

# {{project_name}}
{{description}}

## Commands

- Train: `python -m src.train [experiment=<name>] [overrides]`
- Experiment: `experiments/<name>/run.sh [overrides]` (train, then evaluate val and test)
- Eval: `python -m src.eval run_dir=outputs/<exp>/<run> [split=val|test]`
- Tune (Optuna): `python scripts/tune.py configs/tune/<group>/<name>.yaml`
- Tests: `pytest` (CPU only, synthetic tensors)
- Lint/format: `ruff check . && ruff format .`

## Skills (`.claude/skills/<name>/SKILL.md`): read the matching one before working on that part

- _none yet_

New files and features: document them in the matching skill, not here. Keep this file short.

## Project-specific rules

- _none yet_ (general rules: DL_project.md, imported above)
