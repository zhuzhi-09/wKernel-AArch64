# 日常使用

## 运行命令

下面的命令都在 wKernel-AArch64 文件夹里用 PowerShell 运行。

| 想做的事 | 命令 |
|---|---|
| 进入 Ubuntu | `.\ubuntu.ps1` |
| 进入 Alpine | `.\alpine.ps1` |
| 只运行一条命令 | `.\ubuntu.ps1 /bin/bash -c "uname -a"` |
| 用另一个系统目录 | `.\target\release\wkernel.exe --rootfs D:\别的目录 /bin/bash -il` |

**要运行的程序写完整路径**，只写 `ls` 会提示 `exec ls failed (errno 2)`。最省事的是交给 shell：

```powershell
.\ubuntu.ps1 /bin/bash -c "ls /"
.\ubuntu.ps1 /bin/bash /root/a.sh
```

**第二套系统**：先运行 `.\tools\fetch.ps1 ubuntu -To D:\别的目录`，再用表里最后一行的命令。自己用 7-Zip 或 tar 解压的系统不能直接用，因为缺少记录符号链接的文件。

直接用 `wkernel.exe` 时，还可以在 `--rootfs` 后面加：

| 选项 | 作用 |
|---|---|
| `--cwd /tmp` | 从哪个目录开始，不写就是 `/root` |
| `--env 名字=值` | 设一个环境变量，可以写多次 |

> [!WARNING]
> **同一个系统不要同时开两个窗口。** 两边各记各的符号链接，后写的会盖掉先写的，装软件时系统可能因此坏掉。Ubuntu 和 Alpine 各开一个没有问题。

## 键盘

| 按键 | 作用 |
|---|---|
| Ctrl+C | 只能中断正在等键盘输入的程序。`sleep`、死循环这类正在等待或计算的停不下来 |
| Ctrl+D | 在 bash 和 Python 的空行上按，就是退出；`cat` 这类直接读输入的程序不认 |
| Ctrl+Z | 不起作用 |

程序停不下来时，关掉那个窗口。运行没有把握的程序之前，先把要紧的文件保存好。

## 装软件

- Ubuntu 用 `apt-get`，Alpine 用 `apk`，和平常一样。
- 两个都是最小的系统，刚装好时没有 `python3`、`curl`。Ubuntu 里没有编辑器；Alpine 自带的 `vi` 按 Esc 没有反应，进了输入模式就出不来，所以改文件请在 Windows 上改，见[交换文件](./files.md)。

## 时间

里面的时间是 UTC，比北京时间慢 8 小时。想看北京时间：

```bash
export TZ=CST-8
```

只对当前的 shell 有效。想一直有效，就加到 `/root/.profile` 里。

## 后台程序和服务

没有 systemd，`systemctl` 用不了，服务也不会自动启动，要直接运行服务的程序。

退出 shell 或关掉窗口时，**里面所有的程序都会马上结束**，包括后台的和用 `nohup` 启动的。要让服务一直运行，就让这个窗口开着。
