#!/usr/bin/env bash
# =============================================================================================
#  Experiment run: train the model, then evaluate it on the validation and the test split.
#
#  Usage (from anywhere):
#      experiments/<name>/run.sh                        # the full experiment
#      experiments/<name>/run.sh trainer.max_epochs=2   # extra Hydra overrides (training)
#  GPUs: CUDA_VISIBLE_DEVICES=<ids> experiments/<name>/run.sh
#  Resume a stopped run in its own folder:
#      RUN_DIR=outputs/<name>/<run> experiments/<name>/run.sh \
#          trainer.ckpt_path=outputs/<name>/<run>/checkpoints/last.ckpt
#
#  This folder is the experiment: its name is the run name (exp_name), config.yaml holds its
#  settings on top of configs/experiment/${BASE_EXPERIMENT}.yaml, description.md what differs.
#  Results: outputs/<name>/run_<date-time>/ (checkpoints/, eval/<split>/, eval/<split>_last/)
# =============================================================================================
set -euo pipefail   # stop at the first error, unset variable or failing pipe

# ---- Settings --------------------------------------------------------------------------------
BASE_EXPERIMENT="<base>"          # configs/experiment/<base>.yaml
EVAL_SPLITS=("val" "test")        # evaluated after training

# ---- Paths (derived) -------------------------------------------------------------------------
EXPERIMENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPERIMENT="$(basename "$EXPERIMENT_DIR")"
PROJECT_ROOT="$(cd "$EXPERIMENT_DIR/../.." && pwd)"
export PROJECT_ROOT
RUN_DIR="${RUN_DIR:-outputs/${EXPERIMENT}/run_$(date +%Y-%m-%d_%H-%M-%S)}"

log() { echo "[$(date +%H:%M:%S)] $*"; }

# ---- 1. Environment --------------------------------------------------------------------------
source "$PROJECT_ROOT/scripts/activate_env.sh"              # conda env of data/paths.json
export PYTORCH_CUDA_ALLOC_CONF="expandable_segments:True"   # less GPU memory fragmentation
cd "$PROJECT_ROOT"
log "experiment ${EXPERIMENT} | run ${RUN_DIR}"

# ---- 2. Train --------------------------------------------------------------------------------
log "training ..."
python -m src.train \
    "experiment=${BASE_EXPERIMENT}" \
    "+experiments=${EXPERIMENT}/config" \
    "exp_name=${EXPERIMENT}" \
    "hydra.run.dir=${RUN_DIR}" \
    "$@"

# ---- 3. Evaluate (last checkpoint, then the best validation checkpoint) ----------------------
for split in "${EVAL_SPLITS[@]}"; do
    log "evaluating the last checkpoint on ${split} ..."
    python -m src.eval "run_dir=${RUN_DIR}" "split=${split}" "ckpt=last"
done
for split in "${EVAL_SPLITS[@]}"; do
    log "evaluating the best checkpoint on ${split} ..."
    python -m src.eval "run_dir=${RUN_DIR}" "split=${split}" "ckpt=best"
done

log "done. Results: ${RUN_DIR}/eval/"
