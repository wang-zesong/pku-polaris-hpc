# Slurm jobs and troubleshooting

## Discover, request, and inspect nodes

| Goal | Run on a Polaris login node |
| --- | --- |
| View partitions and node state | `sinfo` or `sinfo -N -p PARTITION` |
| Check partition time limits and other constraints | `scontrol show partition PARTITION` |
| View your jobs and pending reasons | `squeue -u "$USER" -o "%.18i %.12P %.10T %.10M %R"` |
| Check job resources, assigned nodes, and log paths | `scontrol show job JOB_ID` |
| Check your account associations, if permitted | `sacctmgr -n -P show assoc where user="$USER" format=Cluster,Account,Partition,QOS`. If unavailable, use a known successful job or ask the platform. |

Idle nodes can still be subject to account, QoS, reservation, and resource constraints. Slurm normally selects the nodes. For a short interactive session on a verified partition, use `srun -p PARTITION -N 1 -n 1 -c 1 -t 00:10:00 --pty bash` and add parameters required by the account. For multiple interactive steps, use `salloc` to request resources and `srun --pty bash` to enter a compute node. Confirm your location with `hostname`. When finished, exit both the job shell and any allocation shell still holding resources. Batch jobs can log `scontrol show hostnames "$SLURM_JOB_NODELIST"`.

## Choose resources and a parallel execution model

| Workload | Approach |
| --- | --- |
| One serial program | Start with one task and one CPU. Measure elapsed time and memory. |
| Single-node Python, R, or OpenMP threading | Use one task and multiple CPUs. Set the thread count using `SLURM_CPUS_PER_TASK`. With worker pools, also limit BLAS or OpenMP threads per worker. |
| Independent samples or parameter sweeps | Use a job array with stable manifest indexing and cap concurrency with `--array=0-N%K`. Replace `N` with the last index. |
| MPI or hybrid MPI/OpenMP | Set the task count to the number of MPI ranks and threads with `--cpus-per-task`. Select the launcher according to the platform MPI and PMI configuration. Test a small multi-node run first. |
| GPU workload | Verify the partition, GPU model, GPU request syntax, framework, and driver compatibility. Verify device visibility and actual utilization within the job. |

Serial software needs a parallel execution model to benefit from more CPUs or nodes. Compare configurations on small inputs using elapsed time and memory measurements. Split samples with different resource needs into separate batches when useful. Before reusing older site-specific commands, check availability with `command -v`, the Slurm version, and current account conventions. [Polaris job scheduling](https://www.aais.pku.edu.cn/clshpc/sywd/slurmhzydd.htm) · [GPU guide](https://www.aais.pku.edu.cn/clshpc/sywd/GPUjssy.htm) · [MPI/OpenMP guide](https://www.aais.pku.edu.cn/clshpc/sywd/MPIhOpenMP.htm)

## Submit and monitor a job

- For a first submission, use the [minimal CPU job](../assets/cpu-smoke.sbatch). Save it as `cpu-smoke.sbatch` in a verified shared working directory. Run `bash -n cpu-smoke.sbatch`, then `sbatch --partition=PARTITION cpu-smoke.sbatch`, adding account or QoS arguments when required. Keep the job ID. Pass dynamic values as submission arguments because shell variables in Slurm directives are read literally.
- The minimal job writes `polaris-smoke-JOB_ID.out` and `polaris-smoke-JOB_ID.err` in the submission directory. Use `%j` for job-specific paths and `%A_%a` for array logs. Once a log exists, use `tail -n 80 FILE` or `tail -f FILE`. Stopping `tail -f` ends log viewing only. Pending jobs may have no logs yet. Empty logs may also reflect filesystem visibility, directory issues, or application buffering.
- Record phase start, completion, and failure as needed. If you use `tee`, enable `pipefail` or explicitly propagate the program's exit code. Avoid leaving `set -x` enabled throughout. After the job ends, check its state, exit code, and expected outputs.

## Diagnose by job state

When job accounting is available, run:

```bash
sacct -j JOB_ID --format=JobID,JobName,Partition,State,ExitCode,Elapsed,Timelimit,AllocCPUS,ReqMem,MaxRSS,NodeList
```

- **PENDING**: Read the reason from `squeue`. Check priority, resource availability, dependencies, account, and QoS limits. For a blocked dependency, inspect the upstream job. Avoid submitting duplicates.
- **RUNNING**: Check log paths and recent output. If metrics collection is enabled, use `sstat -j JOB_ID.batch --format=JobID,AveRSS,MaxRSS` or inspect the relevant job step.
- **FAILED / OUT_OF_MEMORY / TIMEOUT**: Use stderr, application logs, and job steps to find the first substantive error. MaxRSS may appear only for individual steps, be absent, or miss peaks. It does not represent a node-wide peak. Distinguish host RAM from GPU memory. Use phase timings to decide whether to adjust limits or add checkpointing.
- **COMPLETED with missing outputs**: Verify the working directory and expected output paths. Check exit-code propagation, file sizes, and domain-specific acceptance criteria.
- Before changing a job, collect its ID, redacted directives and launch command, state and reason, relevant log excerpts, and expected results. Rerun only the jobs or array tasks that need it.

[Slurm sbatch](https://slurm.schedmd.com/sbatch.html) · [srun](https://slurm.schedmd.com/srun.html) · [sacct](https://slurm.schedmd.com/sacct.html) · [Job arrays](https://slurm.schedmd.com/job_array.html)
