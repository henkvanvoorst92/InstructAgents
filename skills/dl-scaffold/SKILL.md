---
name: dl-scaffold
description: Set up a new deep learning project repo (PyTorch Lightning + Hydra + MONAI + Optuna + MLflow) - ask the kick-off questions, create the folder tree of DL_project.md with empty .py / __init__.py files and empty config-group files, copy the templates (pyproject.toml, .gitignore, CLAUDE.md, paths.example.json, entry configs, experiment template, pre-commit) and check the result against DL_project.md. Use when the user asks to start, set up or scaffold a new DL project.
---

# Scaffold a new deep learning project

Source of truth: `DL_project.md` in the InstructAgents repo (`../../DL_project.md` from this file).
This skill is the procedure only; every rule (layout, packages, configs, git ignore) comes from there.
If this skill and `DL_project.md` ever differ, `DL_project.md` wins: follow it and fix this file.

Template: `templates/project/` next to this file is the full target repo of `DL_project.md`
("Project file structure"): every folder and file, with the `.py`, `.sh` and config-group `default.yaml`
files empty. Placeholders are `{{name}}`. Empty folders hold a `.gitkeep`.

## 1. Ask first (one round of questions)

- Project name (repo folder and Python package name) and one-line description.
- Task: segmentation, image-to-image, classification, regression, other.
- Data: 2D or 3D, file format (NIfTI, DICOM, Zarr, other), where the raw data lives.
- Target metric and the trivial baseline for comparisons.
- Conda environment name.
- Reference repos or papers to put in `context/`.

Do not install anything or create the environment unless the user asks for it (`DL_project.md`, "Environment").

## 2. Copy the template

- Copy the whole tree: `cp -r <this skill>/templates/project/. <new repo>/`
- Rename `gitignore` to `.gitignore` (it is stored without the dot so it does not apply inside InstructAgents).
- Leave the empty files empty: no code is written during scaffolding.

## 3. Fill in the placeholders

| File | Fill in |
|---|---|
| `pyproject.toml` | `{{project_name}}`, `{{description}}` |
| `CLAUDE.md` | `{{project_name}}`, `{{description}}`, `{{instruct_agents_dir}}` (path from the repo to InstructAgents, relative if possible) |
| `README.md` | `{{project_name}}`, `{{description}}` (the TODO sections stay for the user) |
| `context/README.md` | the papers / repos from step 1 |
| `data/paths.json` | nothing: values stay empty until the user gives them (`paths.example.json` stays empty, it is committed) |
| `experiments/_template/` | nothing (used by skill `dl-new-experiment`) |

## 4. Check against DL_project.md

- Every folder and file of the tree exists; nothing extra at the repo root. If the tree in `DL_project.md`
  and `templates/project/` differ, tell the user (and fix the template after they agree).
- Every config group of "Configs" has a folder with `default.yaml`, and `run_train.yaml` lists each of them.
- `.gitignore` covers every line of "Git ignore" (`git check-ignore -v data/raw/x outputs/x context/x.pdf`
  ignored; `data/splits/x.json`, `context/README.md`, `paths.example.json` not ignored).
- `pyproject.toml` has the packages of "Preferred packages to use" and the ruff rules of "Code style".
- If `git` is set up: `git init` only when the user asks; never commit or push without being asked.

Report what was created and what is still empty (the `.py` files, `default.yaml` files, `data/paths.json` values).

## 5. Changelog

First entry: `changelog/YYYY-MM-DD_HHMM_scaffold.md`, one sentence (project scaffolded from `dl-scaffold`).
