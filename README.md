# 北大北极星集群 Codex 技能

[English README](pku-polaris-hpc-en/README.md)

`pku-polaris-hpc` 帮你用中文完成北京大学北极星高性能计算集群上的日常操作。从第一次登录、跑通一个最小作业，到批量处理科研数据，都可以在 Codex 中直接提问，或让它根据现有代码生成和检查脚本。

## 能做什么

| 场景 | 可以请 Codex 帮你做的事 |
| --- | --- |
| 登录与准备 | 按官方流程梳理 VPN、堡垒机和文件传输，检查共享目录、存储配额和软件环境 |
| 节点与资源 | 查看分区和节点状态，申请交互资源，查询作业实际获配的节点 |
| 提交与排错 | 生成或修改 Slurm 脚本，查询排队原因、运行状态和退出码，定位 stdout、stderr、内存超限和超时 |
| 并行计算 | 根据程序选择单节点多线程、作业数组、MPI 或 GPU，并匹配实际线程数、进程数和资源申请 |
| 科研数据分析 | 根据样本清单生成分批处理和汇总流程，加入小样本试跑、质量检查和失败任务重跑 |

技能安装在运行 Codex 的电脑上。执行集群命令需要你已有的北极星访问权限。具体分区、Account、QoS、软件路径和共享目录以账号当前权限及平台配置为准。

## 安装和调用

在**本地终端**运行以下命令，把技能安装到当前系统用户的 Codex 技能目录：

```bash
mkdir -p "$HOME/.agents/skills"
git clone https://github.com/wang-zesong/pku-polaris-hpc.git \
  "$HOME/.agents/skills/pku-polaris-hpc"
```

如果 Codex 的技能列表里已经有 `pku-polaris-hpc`，可以直接调用现有版本。若只想让当前项目使用此技能，可以把仓库克隆到该项目根目录下的 `.agents/skills/pku-polaris-hpc`。在技能列表中找不到新安装的技能时，重启 Codex。安装路径与发现规则见 [Codex 官方技能文档](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)。

使用时，把 `$pku-polaris-hpc` 加在 **Codex 对话**开头，然后写下你的任务。以下示例可直接粘贴到对话中。

### 英文版技能

[英文版](pku-polaris-hpc-en/SKILL.md)包含相同的操作指导、参考资料和最小作业脚本，在 Codex 中用 `$pku-polaris-hpc-en` 调用。若已按上面的步骤克隆中文版仓库，可以在**本地终端**把英文子目录复制到个人技能目录：

```bash
cp -R "$HOME/.agents/skills/pku-polaris-hpc/pku-polaris-hpc-en" \
  "$HOME/.agents/skills/pku-polaris-hpc-en"
```

如果英文技能已经出现在列表中，直接调用即可。把下方示例中的技能名换成 `$pku-polaris-hpc-en`，即可用英文获得同一流程的指导。

## 北极星新手示例

### 1. 第一次登录和查看分区

> $pku-polaris-hpc 我第一次使用北极星。请从 VPN、堡垒机和登录节点讲起，带我确认当前目录、共享存储和 Slurm 分区。请标注每条命令应该在本地还是登录节点运行。

### 2. 提交第一个 CPU 作业并查看日志

> $pku-polaris-hpc 我已经登录北极星。请用仓库里的 cpu-smoke.sbatch 带我核验可用分区，提交一个最小 CPU 作业，并教我根据 Job ID 找到 stdout、stderr 和最终状态。

也可以直接在**北极星登录节点**试跑。先按平台的文件传输流程，把 [最小作业脚本](assets/cpu-smoke.sbatch) 放到计算节点可访问的共享工作目录，再进入该目录。用 `sinfo` 查看分区，并从课题组已有作业或平台确认账号可用的 CPU 分区。

```bash
sinfo
bash -n cpu-smoke.sbatch && sbatch --partition=PARTITION cpu-smoke.sbatch
```

把 `PARTITION` 换成已确认的分区名。如果该分区要求指定账户或 QoS，在 `sbatch` 中加上对应选项。提交后，把下列命令里的 `JOB_ID` 换成 Slurm 回显的数字：

```bash
squeue -j JOB_ID
sacct -j JOB_ID --format=JobID,State,ExitCode,Elapsed
tail -n 50 polaris-smoke-JOB_ID.out polaris-smoke-JOB_ID.err
```

作业开始运行后才会打开日志文件。正常结束时，stdout 会包含计算节点名和结束时间。如果平台启用了作业记账，可用 `sacct` 检查 `COMPLETED` 与退出码 `0:0`。

### 3. 排查排队、内存超限或缺少结果

> $pku-polaris-hpc 我的作业提交后一直在排队。请先告诉我怎么查 Reason、分区时限和资源请求，再根据我贴出的输出判断下一步该做什么。

如果作业已经结束，可以贴出 Job ID、`sacct` 输出、相关的 stderr 片段和提交脚本里的资源参数。粘贴前移除账号信息、凭据和敏感路径。

### 4. 把一个分析脚本扩展到多个样本

> $pku-polaris-hpc 我有 48 个样本，每个样本运行一次 Python 分析脚本。请先给出一个样本的试跑步骤，再根据我提供的脚本参数生成 samples.tsv 和 Slurm 作业数组，并发上限先设为 4。每个样本要有独立输出和日志，最后教我只重跑失败的数组项。

### 5. 搭建带质控和汇总的分析流程

> $pku-polaris-hpc 我有一批 CSV 文件，想先检查列名和缺失值，再为每个样本生成统计结果，最后汇总成一张表。请给出目录结构、分析脚本、Slurm 提交顺序和结果验收条件，先用两个样本验证。

## 仓库与参考资料

- [技能入口](SKILL.md)
- [北极星登录、软件和存储参考](references/platform.md)
- [Slurm 作业与排错](references/slurm.md)
- [科研数据分析流程](references/pipeline.md)
- [北大北极星官方使用问答](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqsy.htm)
