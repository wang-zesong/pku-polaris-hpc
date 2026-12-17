#!/usr/bin/env bash
#SBATCH --job-name=polaris-smoke
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=00:05:00
#SBATCH --mem=256M
#SBATCH --output=polaris-smoke-%j.out
#SBATCH --error=polaris-smoke-%j.err

set -euo pipefail

printf 'job_id=%s\n' "${SLURM_JOB_ID:?Submit this script with sbatch}"
printf 'started=%s\n' "$(date -u +%FT%TZ)"
printf 'work_dir=%s\n' "$PWD"
printf 'compute_node='
srun --ntasks=1 hostname
printf 'finished=%s\n' "$(date -u +%FT%TZ)"
