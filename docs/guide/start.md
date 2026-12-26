---
lastUpdated: false
editLink: false
---

# 快速开始

<!--@include: ../../README.md#start-->

## 选 Ubuntu 还是 Alpine

| | Ubuntu 24.04 | Alpine 3.25 |
|---|---|---|
| 启动命令 | `.\ubuntu.ps1` | `.\alpine.ps1` |
| 装软件 | `apt`，很慢 | `apk`，几秒钟 |
| 编辑文件 | vim 正常 | 自带的 `vi` 用不了，在 Windows 上编辑 |
| 适合 | 平常用、要运行为 Ubuntu 编译的程序 | 只运行几条命令，或者想装得快 |

拿不准就用 Ubuntu。两个可以都装，互不影响。

## 进去以后

看到 `root@wkernel:~#`（Alpine 是 `wkernel:~#`）就是进去了。先更新软件列表，再装需要的东西：

::: code-group
```bash [Ubuntu]
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y python3 vim-tiny
```
```bash [Alpine]
apk add python3
```
:::

第一行让安装过程不停下来提问，例如问时区。Ubuntu 里装这两个大约要两三分钟，停在 `Updating certificates` 之类的地方时耐心等。

想看首页图里的那种系统信息，在 Alpine 里运行：

```bash
apk add fastfetch
fastfetch
```

里面的处理器、内存和硬盘是写死的数，不是电脑的真实情况。

输入 `exit` 退出，窗口回到 PowerShell。装好的软件和文件都会留着。

> [!WARNING]
> **Ctrl+C 停不下正在计算或等待的程序**，关掉窗口才行。见[键盘](./use.md#键盘)。

接下来：[日常使用](./use.md)、[和 Windows 交换文件](./files.md)。
