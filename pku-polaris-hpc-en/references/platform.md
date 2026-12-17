# Polaris platform reference

## Official sources

- Usage FAQs and software examples. [Polaris usage](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqsy.htm)
- Verify VPN, bastion access, and file transfer options for the user's account. [Login guide](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqdl.htm) · [Bastion login and transfers](https://www.aais.pku.edu.cn/clshpc/info/1042/3011.htm)
- Use the public resource table for historical context on partitions, GPUs, filesystems, and account associations. It lists partitions such as `debug` and `debug_gpu`. Verify details against current associations, scheduler configuration, and platform notices. [Compute resources](https://www.aais.pku.edu.cn/clshpc/zyjf/jszyjs.htm)
- Look up application installation and environment setup. [Software resources](https://www.aais.pku.edu.cn/clshpc/zyjf/rjzy.htm)
- Verify the applicable agreement, billing units, and restrictions on GPU partitions. The public price table is labeled 2024. Estimate charges using the current agreement. [Pricing](https://www.aais.pku.edu.cn/clshpc/zyjf/jfbz.htm) · [Platform contacts](https://www.aais.pku.edu.cn/clshpc/lxwm.htm)

## Getting started and daily checks

- Diagnose login problems in order: VPN reachability, bastion enrollment, target host, authentication, and directory access. Ask for a redacted error and the step that produced it. Use the official transfer method enabled for the account. Provide SFTP or rsync commands when the account supports them, and explain local and remote paths, resuming transfers, and verification.
- On the login node, use `hostname`, `pwd`, and `ls -ld PATH` to check location and permissions. For a given path, check filesystem capacity and inodes with `df -h PATH` and `df -i PATH`. User or group quotas can still apply when the filesystem has free space. Use the platform's quota command.
- Store project data on approved shared storage. Use a small job in the chosen partition to verify that it can read inputs and write outputs. Verify file counts or checksums after transfer. Use node-local scratch only when provided and suitable, and arrange to copy results back to persistent storage.
- Verify software with `command -v PROGRAM`, a version command, and a minimal example. Explicitly load modules, platform setup scripts, Conda, or an approved container as appropriate. Verify the setup in a non-interactive shell before troubleshooting Python or R packages, dynamic libraries, or CUDA. Limit compatibility changes to the project or individual process.
- Keep heavy computations, long analyses, and high-volume I/O off login nodes. For interactive Jupyter or GPU checks, use the platform-approved access method for allocated resources.
