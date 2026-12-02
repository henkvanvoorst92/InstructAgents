# Overview
These instructions guide the setup of a deep learning project.

## Project file structure
To set up a new project repo, follow skill `dl-scaffold` (`skills/dl-scaffold/SKILL.md` in this repo).
The tree below is the target layout it creates (empty .py and __init__.py files); the skill's
`templates/project/` holds exactly this tree.

my-project/
├── CLAUDE.md
├── README.md                # setup, data source / license / folder layout, train, evaluate
├── pyproject.toml           # version ranges, optional groups [dev], [tune], [preprocess]
├── requirements.txt         # exact pins of the working environment
├── paths.example.json       # keys of data/paths.json with empty values (committed)
├── .pre-commit-config.yaml  # ruff before each commit
├── .gitignore               # see "Git ignore" below
├── .claude/skills/          # project skills: <name>/SKILL.md (server skills gitignored)
├── archive/                 # retired code kept for reference (excluded from ruff)
├── changelog/               # one file per change: YYYY-MM-DD_HHMM_<topic>.md
├── context/                 # papers, notes, links to related repos
│   └── README.md            # lists each item
├── configs/                 # Hydra config groups (see "Configs")
│   ├── run_train.yaml       # entry config of src/train.py
│   ├── run_eval.yaml        # entry config of src/eval.py
│   ├── run_inference.yaml   # entry config of src/inference.py
│   ├── augmentation/ callbacks/ data/ dataloaders/ debug/ eval/ hydra/ inference/ logger/
│   │   losses/ models/ normalization/ paths/ schedulers/ train/ trainer/   # each with default.yaml
│   ├── experiment/          # base experiment types: <name>.yaml
│   └── tune/                # Optuna study files: <group>/<name>.yaml
├── data/                    # gitignored, except data/splits/
│   ├── raw/                 # read-only source data
│   ├── processed/           # output of preprocess/
│   ├── splits/              # versioned split files (*.json), committed
│   ├── figures/<topic>/     # every figure / HTML page made to look at
│   ├── pretrained/          # pretrained weights
│   └── paths.json           # machine-specific locations (not committed)
├── experiments/             # one folder per concrete experiment (see "Experiments")
│   └── _template/           # config.yaml, description.md, run.sh: copied for a new experiment
├── preprocess/              # scripts only: read data/raw, write data/processed
├── notebooks/               # exploration only
├── outputs/                 # checkpoints, logs (gitignored; may be a symlink)
├── scripts/
│   ├── activate_env.sh      # activate the conda env of data/paths.json (CONDA_ENV)
│   ├── conda_env.py         # CONDA_ENV candidates of data/paths.json, for activate_env.sh
│   ├── resolve_path.py      # print a data/paths.json location for shell scripts
│   ├── make_splits.py       # create the versioned subject-level splits once
│   ├── tune.py              # Optuna studies of configs/tune/
│   └── aggregate_runs.py    # mean ± std over seeds / folds
├── src/
│   ├── train.py             # Hydra entry point: compose config, build objects, call a trainer
│   ├── eval.py              # Hydra entry point: load a saved run config, evaluate
│   ├── inference.py         # Hydra entry point: predict new data with a saved run
│   ├── dataloaders/         # create separate files below, repo for loading/transforming data
│   │   ├── datasets.py      # Dataset classes / MONAI dataset construction
│   │   ├── dataloaders.py   # DataLoader / LightningDataModule setup
│   │   └── transforms.py    # train/val/test transform pipelines
│   ├── models/              # full models and architectures
│   │   └── modules/         # building blocks for models such as convblocks or entire unet architectures
│   ├── train_utils/
│   │   ├── build.py         # datamodule, LightningModule and Trainer from the config
│   │   ├── callbacks.py     # callbacks from the config (incl. the non-finite loss stop)
│   │   ├── logger.py        # trackers (MLflow), hyperparameter logging
│   │   ├── losses.py        # loss functions
│   │   ├── optimizers.py    # optimizers
│   │   ├── plotters.py      # plotting during training
│   │   ├── oom_fallback.py  # smaller micro-batches after a CUDA out-of-memory error
│   │   └── tune_space.py    # search space of a configs/tune/ study file
│   ├── trainers/            # `LightningModule`s that wrap a model, loss, optimizer and metrics
│   └── utils/
│       ├── seeding.py       # seeding
│       ├── logging.py       # get_logger
│       ├── metrics.py       # metric definitions (monai.metrics / torchmetrics)
│       ├── plotters.py      # plotting of results
│       ├── paths.py         # data/paths.json locations, outputs symlink
│       ├── checkpoints.py   # find / load best and last checkpoints of a run
│       ├── evaluation.py    # evaluation loop, per-case metrics
│       ├── results.py       # write metrics.json / per-case tables
│       └── normalization.py # intensity normalization
└── tests/                   # tiny-batch CPU tests
    ├── conftest.py          # tiny config overrides, synthetic data fixtures
    ├── test_configs.py      # config composition, instantiate of every experiment
    ├── test_models.py       # forward pass shapes
    ├── test_dataloaders.py  # datasets, transforms, batches
    └── test_training.py     # loss decreases over a few steps

## Git ignore
- `data/*` with `!data/splits/` and `!data/splits/**` (splits are versioned, all other data is not).
- `outputs/` and `outputs` (the folder or its symlink), `multirun/`, `scratch/`.
- `context/*.pdf` (keep `context/README.md` committed).
- `__pycache__/`, `*.py[cod]`, `*.egg-info/`, `.pytest_cache/`, `.ruff_cache/`, `build/`, `dist/`.
- `.ipynb_checkpoints/`, `.idea/`, `.vscode/`.
- `mlruns/`, `mlartifacts/`, `lightning_logs/`, `wandb/`.
- Server-specific skills (`.claude/skills/<server>/`): local only.

## Preferred packages to use
- PyTorch for general structure with PyTorch Lightning for train and eval.
- MONAI: preferred option for models, dataloaders, transforms, metrics and utils.
- Hydra + OmegaConf for configs (see "Configs").
- Optuna for hyperparameter tuning (see "Hyperparameter tuning").
- MLflow as the default experiment tracker; TensorBoard optional.
- `torchmetrics` (with `monai.metrics`) for metrics, `einops` for tensor reshaping.
- Medical image IO: `nibabel`, `SimpleITK`; `zarr` for fast patch reads of large volumes.
- Results and figures: `pandas`, `openpyxl`, `matplotlib`.
- Dev: `pytest`, `ruff`, `pre-commit` (runs ruff before each commit), `jupyter`.

## Environment
- Conda by default: one environment per project, its name recorded in `data/paths.json` (`CONDA_ENV`).
  `scripts/activate_env.sh` activates it from shell scripts.
- Version ranges in `pyproject.toml`, exact pins of the working environment in `requirements.txt`.
  Update the pins when a package is added or upgraded.
- Before installing PyTorch on a machine, check that the CUDA build of the wheel is supported by that
  machine's driver (`nvidia-smi`); pick the matching `cu*` index if the default build is newer.
- Only install or create environment when explicitly prompted.

## Paths
- Machine-specific locations (data, outputs, code checkout, conda env) live only in `data/paths.json`,
  as lists of candidates: the first one that exists on the machine is used. An environment variable
  (e.g. `PROJECT_DATA`) overrides it.
- `paths.example.json` (repo root, committed) holds the keys with empty values; copy it to
  `data/paths.json` on each machine and fill in that machine's locations.
- `PROJECT_ROOT` points at the checkout, so entry points work from any working directory.
- `outputs/` may be a symlink to the outputs location of `data/paths.json`.
- Never read data or write outputs through a network mount (sshfs, NFS): run the job on the machine
  that holds the data.

## Configs
- Hydra structure following https://github.com/ashleve/lightning-hydra-template: one folder per config
  group, selected by override (e.g. `models=unet`, `logger=mlflow`).
- Entry configs: `configs/run_train.yaml`, `configs/run_eval.yaml`, `configs/run_inference.yaml`.
- Config groups (each a folder with a `default.yaml`): `augmentation/`, `callbacks/`, `data/`,
  `dataloaders/`, `debug/`, `eval/`, `experiment/`, `hydra/`, `inference/`, `logger/`, `losses/`, `models/`,
  `normalization/`, `paths/`, `schedulers/` (learning rate), `train/`, `trainer/`.
- `configs/tune/`: Optuna study files (see "Hyperparameter tuning").
- Behaviour changes go through config, not code.

## Hyperparameter tuning
- Optuna, driven by `scripts/tune.py`, not the Hydra sweeper plugin.
- One study file per study in `configs/tune/<group>/<name>.yaml`: study name, storage (SQLite on local
  disk, or a database URL for several machines), sampler and seed, objectives, the base overrides and
  the search space as `params` that map to Hydra overrides.
- Studies are resumable; the same combination is never trained twice in a study.
- Never tune on the test split.
- Each tuned setup that is kept becomes its own experiment folder (`experiments/<name>/`).

## Experiments
New experiment: follow skill `dl-new-experiment` (`skills/dl-new-experiment/SKILL.md` in this repo).
- `configs/experiment/<name>.yaml`: a base experiment type (which trainer, model and loss).
- `experiments/<name>/`: one concrete experiment, with
  - `config.yaml`: every setting that defines the run written out, on top of a base experiment, so the run
    does not change when defaults change;
  - `description.md`: what this experiment tests and how it differs from the reference;
  - `run.sh`: activate the environment, train, then evaluate on val and test (best and last checkpoint).
- The folder name is `exp_name` and the run name.
- Every comparison includes a trivial baseline (e.g. predict the input, the mean, or a copy of t0).

## Code style
- Type hints on public functions, Google-style docstrings, `ruff` for lint and format.
- `pathlib` instead of `os.path`. No wildcard imports. No `print`, use the logger.
- Enforce these in `pyproject.toml` with ruff rules `E`, `F`, `I`, `UP`, `B`, `T20`, `PTH`, `D` (google).
- Shapes in comments or docstrings for tensor-heavy code (e.g. `# (B, C, H, W, D)`).

## Data rules
- Never commit data or outputs. Raw data in `data/raw` is read-only.
- `preprocess/` holds scripts only; preprocessed data is written to `data/processed/`.
- Splits are created once, saved to a file (e.g. `data/splits/*.json`) and versioned. Never re-split randomly per run.
- Split at the subject/patient level to avoid leakage. The test set is used only for final evaluation.
- Document the data source, license and expected folder layout in the README.

## Training and checkpoints
- Use Lightning `ModelCheckpoint` (monitor a validation metric, `save_top_k=3`, plus `last.ckpt`).
- Use `EarlyStopping` and `LearningRateMonitor` through config, not code.
- Stop training when the loss becomes non-finite (NaN / inf), on by default (`EarlyStopping(check_finite=True)`
  and a check on the training loss).
- On a CUDA out-of-memory error, fall back to smaller micro-batches with gradient accumulation (same
  effective batch) and continue from `last.ckpt`; on by default (`trainer.oom_accumulate: true`).
- Set `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True` in launch scripts.
- Mixed precision, gradient clipping and accumulation are trainer config values.
- Resume with `trainer.ckpt_path=...`, never by editing code.

## Logging and experiment tracking
- MLflow by default, selected via the `logger/` config group (TensorBoard optional).
- Log the resolved config, git commit hash, `pip freeze` or lockfile hash, and seed.
- Use `self.log(..., sync_dist=True)` for metrics so they are correct under DDP.
- Run names come from `exp_name`, not free text.

## Reproducibility
- `seed_everything(seed, workers=True)` once at the top of `main`.
- Optional `trainer.deterministic=true` for debugging. Note the speed cost.
- `eval.py` loads the saved `.hydra/config.yaml` of the run, not the current configs.

## Evaluation
- Metrics come from `monai.metrics` or `torchmetrics`, defined in `utils/metrics.py`.
- For volumetric inputs use `sliding_window_inference`. Put ROI size and overlap in config.
- Report mean ± std over seeds or folds, not just the best run (`scripts/aggregate_runs.py`).
- Save predictions and per-case metrics to `outputs/<run>/eval/`.

## Testing
- Tiny-batch CPU tests only: forward pass shape, loss decreases over a few steps, config composition, `instantiate` of every experiment.
- No GPU and no real data (use synthetic tensors). No fixed time limit.

## Agent working rules
- Log every change in `changelog/YYYY-MM-DD_HHMM_<topic>.md`: one file per change, one sentence.
- Figures and HTML pages made to look at go only to `data/figures/<topic>/`, never elsewhere in the repo.
- Never push to or pull from GitHub or servers unless the user asks for it.
- Keep the project `CLAUDE.md` short: commands and rules. Document new files and features in the
  matching skill (`.claude/skills/<name>/SKILL.md`), not in `CLAUDE.md`.
