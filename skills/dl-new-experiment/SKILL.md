---
name: dl-new-experiment
description: Create a new experiment in a deep learning project set up by dl-scaffold - copy experiments/_template/ to experiments/<name>/, write config.yaml with every training setting written out (from the composed Hydra config), description.md (question, differences from the reference, baseline) and run.sh (train, then evaluate val and test), and check that the experiment composes. Use when the user asks for a new experiment, run, ablation or a kept setup from a tune study.
---

# New experiment

Source of truth: `DL_project.md` in the InstructAgents repo (`../../DL_project.md` from this file),
section "Experiments". This skill is the procedure only; if the two differ, `DL_project.md` wins: follow
it and fix this file. The template folder `experiments/_template/` comes from skill `dl-scaffold`
(`../dl-scaffold/templates/project/experiments/_template/` if the project has none).

## 1. Ask first

- Name of the experiment (folder name = `exp_name` = run name).
- Base experiment type (`configs/experiment/<base>.yaml`) and the reference experiment (`experiments/<reference>/`),
  if any.
- What changes compared to the reference, and why (the question the experiment answers).
- The trivial baseline it is compared to (`DL_project.md`: every comparison has one).
- Split file (`data/splits/<file>.json`) and the monitored validation metric.
- Machine and GPUs.

## 2. Create the folder

- Copy `experiments/_template/` to `experiments/<name>/` (`run.sh` stays executable).
- `run.sh`: set `BASE_EXPERIMENT`; nothing else should need changing.

## 3. Write config.yaml with every setting

Settings come from the composed config, not from memory:

1. Compose the base with the changes and print it:
   `python -m src.train experiment=<base> <changes as overrides> --cfg job`
   (for a reference experiment: `experiment=<base> +experiments=<reference>/config <changes>`).
2. Copy the groups that define the training into `config.yaml` (`data`, `normalization`, `augmentation`,
   `dataloaders`, `models`, `losses`, `train`, `schedulers`, `trainer`) plus `exp_name` and `seed`.
   Leave out `paths`, `logger`, `callbacks`, `hydra`. Comment each changed value with why.
3. Check: `python -m src.train experiment=<base> +experiments=<name>/config --cfg job` gives the same
   values as step 1 (diff the two outputs, ignoring `exp_name`).

## 4. Write description.md

Fill every bullet of the template: question, base and reference, each changed setting, baseline, split,
metric and checkpoint selection, machine / GPUs.

## 5. Check before the real run

- Once `src/train.py` exists: `experiments/<name>/run.sh trainer.fast_dev_run=true` on CPU or one GPU.
- Do not start the full run unless the user asks; when asked, follow the project's deployment / server skill.

## 6. Changelog

`changelog/YYYY-MM-DD_HHMM_<name>.md`: one sentence (experiment `<name>` added: what it tests).
