# PKU Polaris HPC Skill for Codex

[简体中文](../README.md)

Use `pku-polaris-hpc-en` to work with Peking University's Polaris high-performance computing cluster in English. Ask Codex to walk you through your first login and Slurm job, troubleshoot a failed run, or turn an existing analysis script into a reproducible batch workflow.

## What it can do

| Task | How the skill helps |
| --- | --- |
| Connect and set up | Walk through VPN access, bastion login, and file transfers. Check shared directories, storage quotas, and software environments. |
| Find and request resources | Inspect partitions and node states, request an interactive allocation, and identify the nodes assigned to a job. |
| Submit and debug jobs | Generate or revise Slurm scripts, inspect pending reasons and exit codes, find stdout and stderr, and diagnose memory limits and timeouts. |
| Run in parallel | Choose single-node threading, job arrays, MPI, or GPUs, and match the resource request to how the program runs. |
| Build research workflows | Create a sample manifest, run a pilot, add quality checks and aggregation, and rerun failed tasks. |

Install the skill on the machine where you run Codex. Running cluster commands requires an authorized Polaris account. Verify partition, account, QoS, software, and shared storage details for your account before submitting a job.

## Install and invoke

If `pku-polaris-hpc-en` already appears in your Codex skill list, you can invoke it directly. Otherwise, run these commands in your **local terminal** from a directory where you want to keep a checkout:

```bash
git clone https://github.com/wang-zesong/pku-polaris-hpc.git
mkdir -p "$HOME/.agents/skills"
cp -R pku-polaris-hpc/pku-polaris-hpc-en "$HOME/.agents/skills/"
```

If you already have a checkout, use its `pku-polaris-hpc-en` subdirectory and skip the clone. For a project-only installation, copy that folder into `.agents/skills/` at the project root. If the new skill does not appear, restart Codex. [Codex skill locations](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

In a **Codex conversation**, start your prompt with `$pku-polaris-hpc-en`, followed by your question. You can paste any of the examples below.

## Beginner examples

### 1. Log in and find available partitions

> $pku-polaris-hpc-en I'm using Polaris for the first time. Walk me through VPN access and bastion login, then help me check my working directory, shared storage, and Slurm partitions. Label each command with where to run it.

### 2. Submit a first CPU job and find its logs

> $pku-polaris-hpc-en I'm logged in to Polaris. Use cpu-smoke.sbatch from this repository to help me verify an available CPU partition, submit a minimal job, and use its job ID to find stdout, stderr, and the final state.

To run the example yourself, transfer [cpu-smoke.sbatch](assets/cpu-smoke.sbatch) to a shared directory accessible from both your login node and compute nodes. On the **Polaris login node**, enter that directory and run:

```bash
sinfo
```

Verify which CPU partition your account can use with a previously successful job or with the platform. On the **Polaris login node**, replace `PARTITION` with the verified name. Add `--account` or `--qos` if required.

```bash
bash -n cpu-smoke.sbatch && sbatch --partition=PARTITION cpu-smoke.sbatch
```

Replace `JOB_ID` below with the number printed by `sbatch`. Run these commands on the **Polaris login node**, from the submission directory:

```bash
squeue -j JOB_ID -o "%.18i %.12P %.10T %.5D %R"
sacct -j JOB_ID --format=JobID,State,ExitCode,Elapsed
tail -n 50 polaris-smoke-JOB_ID.out polaris-smoke-JOB_ID.err
```

Logs may appear once the job starts. A successful run prints the compute node name and finish time to stdout. When job accounting is available, look for `COMPLETED` and exit code `0:0` in `sacct`.

### 3. Troubleshoot a stalled or failed job

> $pku-polaris-hpc-en My job has been pending since submission. Show me how to check its pending reason, partition time limit, and resource request. Then help me interpret the output I paste.

For a job that has already ended, share its job ID, relevant `sacct` rows, a stderr excerpt, and the resource directives from the submission script. Remove credentials and sensitive paths first.

### 4. Run an existing analysis across many samples

> $pku-polaris-hpc-en I have 48 samples and one Python analysis script to run on each sample. Start with a one-sample pilot. Given the script arguments, generate samples.tsv and a Slurm job array with a concurrency limit of four. Give each sample its own output and log files, and show me how to rerun failed array tasks.

### 5. Build a pipeline with quality checks and aggregation

> $pku-polaris-hpc-en I have a batch of CSV files. Check column names and missing values, generate per-sample statistics, and combine the results into one table. Provide the directory layout, analysis scripts, Slurm submission order, and output checks. Start with two samples.

## Skill files and references

- [Skill instructions](SKILL.md)
- [Polaris access, software, and storage](references/platform.md)
- [Slurm jobs and troubleshooting](references/slurm.md)
- [Research data workflows](references/pipeline.md)
- [Official PKU Polaris usage guide](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqsy.htm)
