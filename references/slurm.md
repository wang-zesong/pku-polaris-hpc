# Slurm 作业与排错

## 查询、申请与查看获配节点

| 目标 | 在北极星登录节点执行 |
| --- | --- |
| 查询当前分区与状态 | `sinfo` 或 `sinfo -N -p PARTITION` |
| 看分区时限、节点等限制 | `scontrol show partition PARTITION` |
| 看自己的队列与等待原因 | `squeue -u "$USER" -o "%.18i %.12P %.10T %.10M %R"` |
| 看单个作业的资源、获配节点和日志路径 | `scontrol show job JOB_ID` |
| 看自己的账号关联（平台允许时） | `sacctmgr -n -P show assoc where user="$USER" format=Cluster,Account,Partition,QOS`。若不可查，用已成功作业或平台确认。 |

空闲节点仍可能受账户、QoS、预约与资源形状限制。通常由 Slurm 选节点。短时交互式调试使用已核验的分区，例如 `srun -p PARTITION -N 1 -n 1 -c 1 -t 00:10:00 --pty bash`，按账号要求补充参数。需要多步交互时可用 `salloc` 申请后用 `srun --pty bash` 进入计算节点。用 `hostname` 确认位置，结束时退出作业 shell 和仍持有资源的分配。批处理可将 `scontrol show hostnames "$SLURM_JOB_NODELIST"` 写入日志。

## 资源与并行选型

| 工作负载 | 对应做法 |
| --- | --- |
| 单样本串行程序 | 1 个 task、1 个 CPU，先测运行时间和内存 |
| Python/R 或 OpenMP 单节点多线程 | 1 个 task、多个 CPU，按 `SLURM_CPUS_PER_TASK` 设程序线程。进程池同时限制每进程 BLAS/OpenMP 线程 |
| 独立样本或参数扫描 | 作业数组，固定索引和 manifest 行映射，用 `--array=0-N%K` 限制并发，`N` 用实际末索引替换 |
| MPI 或 MPI+OpenMP | 用 task 数表达 MPI ranks，线程用 `--cpus-per-task`。按平台 MPI/PMI 配置选择启动器，先做最小跨节点测试 |
| GPU 程序 | 核验分区、卡型、GPU 申请语法、框架与驱动兼容性，在作业内检查 GPU 可见性和应用是否实际使用 GPU |

增加节点或 CPU 不会自动并行化串行程序。用小规模计时与内存记录比较资源配置，必要时把不同资源需求的样本拆批。北极星官网有早期的本地命令示例，沿用前可检查 `command -v`、实际 Slurm 版本和账户约定。[北极星作业调度](https://www.aais.pku.edu.cn/clshpc/sywd/slurmhzydd.htm) · [GPU 专题](https://www.aais.pku.edu.cn/clshpc/sywd/GPUjssy.htm) · [MPI/OpenMP 专题](https://www.aais.pku.edu.cn/clshpc/sywd/MPIhOpenMP.htm)

## 提交与查看过程

- 初次作业可从 [CPU 最小作业](../assets/cpu-smoke.sbatch) 开始。在已核验的共享工作目录保存为 `cpu-smoke.sbatch`，先执行 `bash -n cpu-smoke.sbatch`，再用 `sbatch --partition=PARTITION cpu-smoke.sbatch`，按需传入账户与 QoS。保留回显的 Job ID。指令里的普通 shell 变量不会展开。动态值通过提交参数传入。
- 最小作业在提交目录产生 `polaris-smoke-JOB_ID.out` 和 `polaris-smoke-JOB_ID.err`。其他作业用 `%j` 区分作业，数组用 `%A_%a` 区分数组与子任务。文件存在时用 `tail -n 80 文件` 或 `tail -f 文件`。停止 `tail -f` 只会退出日志查看。PENDING 时日志可能还未创建。空日志还可能与目录、文件系统可见性或程序输出缓冲有关。
- 流程中按需记录阶段开始、结束和失败。若用 `tee`，保持 `pipefail` 或显式传播主程序退出码。避免全程开启 `set -x`。作业结束后同时看状态、退出码和实际产物。

## 按状态缩小范围

在有作业记账功能时，用：

```bash
sacct -j JOB_ID --format=JobID,JobName,Partition,State,ExitCode,Elapsed,Timelimit,AllocCPUS,ReqMem,MaxRSS,NodeList
```

- **PENDING**：读 `squeue` 的 Reason。区分优先级、资源不足、依赖、账户和 QoS 限制。依赖作业不动时查上游状态。避免反复投递同一个任务。
- **RUNNING**：看日志路径与最近输出。需要内存等在线统计时，若平台启用采集，可用 `sstat -j JOB_ID.batch --format=JobID,AveRSS,MaxRSS` 或查看实际使用的步骤。
- **FAILED / OUT_OF_MEMORY / TIMEOUT**：结合 stderr、应用日志和步骤记录定位第一个实质性错误。MaxRSS 可能只出现在步骤行、为空或采样不足，不能当作整节点峰值。OOM 区分主机内存和 GPU 显存。超时结合阶段耗时判断资源或检查点需求。
- **COMPLETED 但缺产物**：确认工作目录及程序目标路径，再查退出码传播、输出文件大小和业务验收条件。
- 调整前尽量收集 Job ID、脱敏的 `#SBATCH` 与启动命令、状态及 Reason、相关日志片段和预期结果。只重跑确认需要的作业或数组项。

[Slurm sbatch](https://slurm.schedmd.com/sbatch.html) · [srun](https://slurm.schedmd.com/srun.html) · [sacct](https://slurm.schedmd.com/sacct.html) · [作业数组](https://slurm.schedmd.com/job_array.html)
