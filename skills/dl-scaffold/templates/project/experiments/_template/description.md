# Experiment <name>: <short title>

- **Question:** what this experiment tests.
- **Base:** `configs/experiment/<base>.yaml`; reference experiment: `experiments/<reference>/`.
- **Differs from the reference:** every changed setting, one bullet each.
- **Baseline:** the trivial baseline it is compared to.
- **Data:** split file (`data/splits/<file>.json`, train / val / test counts).
- **Evaluation:** metric(s), checkpoint selection (monitored metric), splits evaluated.
- **Machine / GPUs:** where it runs.
