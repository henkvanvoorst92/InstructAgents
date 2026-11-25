# Overview
These instructions guide the setup a deep learning project.

## Project file structure
When asked to setup the project repo: create scaffold below including empty .py and __init__.py files 

my-project/
├── CLAUDE.md
├── pyproject.toml
├── .gitignore 	      # do not upload data/, outputs/, __pycache__/, ipynb_checkpoints/ , .idea/, scratch/, /.vscode/, context/
├── context/ 		  # contains documents for context for your project such as papers or links to git repos
├── configs/          # Hydra/YAML experiment configs
├── data/             # gitignored
├── preprocess_data/  # scripts for preparing data 
├── notebooks/        # exploration only
├── outputs/          # checkpoints, logs (gitignored)
├── scripts/          # one-off utilities
├── src/
│   ├── dataloaders/         # create separate files below, repo for loading/transforming data
│   │   ├── datasets.py      # Dataset classes / MONAI dataset construction
│   │   ├── dataloaders.py   # DataLoader / LightningDataModule setup
│   │   └── transforms.py    # train/val/test transform pipelines
│   ├── models/       	     # full models and architectures modules 
│   │	└── modules	     # building blocks for models such as convblocks or entire unet architectures
│   ├── train_utils/         # loss functions, optimizers, plotting during training, logging
│   ├── trainers/     # `LightningModule`s that wrap a model, loss, optimizer and metrics, plus callbacks
│   ├── train.py      # Hydra entry point: compose config, build objects, call a trainer
│   ├── eval.py       # Hydra entry point: load a saved run config, evaluate
│   └── utils/        # seeding, logging, metrics, plotting
└── tests/            # tiny-batch CPU tests

## Preferred packages to use
- Hydra YAML files for default configurations (configs/). Add subfiles for deafult configs with hydra yamls for augmentation, callbacks, data, dataloaders, eval, loggers, losses, models, normalization, paths for input and output, run_eval, run_train, schedulers for learning rate, train, trainer, inference.
- Use hydra structure following: https://github.com/ashleve/lightning-hydra-template
- Optuna for hyperparameter tuning with a separate tuning folder inside configs.
- Pytorch for general structure with pytorch lightning for train and eval. 
- Preferred options for models, dataloaders, and utils: MONAI
- Only install or create environment when explicitly prompted

## Code style
- Type hints on public functions, Google-style docstrings, `ruff` for lint and format.
- `pathlib` instead of `os.path`. No wildcard imports. No `print`, use the logger.
- Shapes in comments or docstrings for tensor-heavy code (e.g. `# (B, C, H, W, D)`).

## Data rules
- Never commit data or outputs. Raw data in `data/raw` is read-only.
- Splits are created once, saved to a file (e.g. `data/splits/*.json`) and versioned. Never re-split randomly per run.
- Split at the subject/patient level to avoid leakage. The test set is used only for final evaluation.
- Document the data source, license and expected folder layout in the README.

## Training and checkpoints
- Use Lightning `ModelCheckpoint` (monitor a validation metric, `save_top_k=3`, plus `last.ckpt`).
- Use `EarlyStopping` and `LearningRateMonitor` through config, not code.
- Mixed precision, gradient clipping and accumulation are trainer config values.
- Resume with `trainer.ckpt_path=...`, never by editing code.

## Logging and experiment tracking
- One tracker (W&B, TensorBoard or MLflow), selected via the `logger/` config group.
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
- Report mean ± std over seeds or folds, not just the best run.
- Save predictions and per-case metrics to `outputs/<run>/eval/`.

## Testing
- Tiny-batch CPU tests only: forward pass shape, loss decreases over a few steps, config composition, `instantiate` of every experiment.
- Tests must run in under about 1 minute with no GPU and no real data (use synthetic tensors).
