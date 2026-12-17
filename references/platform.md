# 北极星平台参考

## 官方入口与证据

- 使用问答与软件案例。[北极星集群使用](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqsy.htm)
- 按账号绑定情况核对 VPN、堡垒机入口和文件传输方式。[登录专题](https://www.aais.pku.edu.cn/clshpc/sywd/bjxjqdl.htm) · [图形界面堡垒机登录及传输](https://www.aais.pku.edu.cn/clshpc/info/1042/3011.htm)
- 查看分区、GPU、共享文件系统和账户搭配的历史线索。公开资源表列有 `debug`、`debug_gpu` 和多种共享文件系统。以当前账号关联、调度器配置和平台最新通知为准。[计算资源介绍](https://www.aais.pku.edu.cn/clshpc/zyjf/jszyjs.htm)
- 查应用安装和集群加载方式。[软件资源](https://www.aais.pku.edu.cn/clshpc/zyjf/rjzy.htm)
- 核对当前合同、计费方式及 GPU 分区约束。公开页面标题标注 2024 年，费用按实际协议估计。[计费标准](https://www.aais.pku.edu.cn/clshpc/zyjf/jfbz.htm) · [平台联系方式](https://www.aais.pku.edu.cn/clshpc/lxwm.htm)

## 首次使用与日常检查

- 登录故障按 VPN 连通、堡垒机绑定、目标资产、认证、登录后目录访问逐层定位。索取脱敏错误文本与发生步骤。文件传输优先按已开通的官方路径操作。账号支持相应协议时再给 SFTP 或 rsync 命令，说明本地与远端路径、续传和传后校验。
- 在登录节点用 `hostname`、`pwd`、`ls -ld 路径` 确认位置和目录权限。对指定路径检查文件系统容量和 inode，例如 `df -h 路径`、`df -i 路径`。文件系统有空间仍可能遇到个人或课题组配额。使用平台指定的配额命令。
- 项目数据用获准的共享路径。先在选定分区的小作业里验证输入可读、输出可写，以及搬运前后文件数或校验和。节点临时目录仅在平台提供且适合任务时使用，安排把结果复制回持久存储。
- 软件用 `command -v 程序`、版本命令和最小样例检查。按实际安装方式在批处理脚本中显式加载模块、平台初始化脚本、Conda 或获准的容器。先确认非交互 shell 可用，再处理 Python/R 包、动态库或 CUDA 版本冲突。兼容性调整限定在项目或单个进程。
- 避免在登录节点做重计算、长时分析和高负载 I/O。需要交互式 Jupyter 或 GPU 自检时，使用平台认可的连接方式进入获配资源。
