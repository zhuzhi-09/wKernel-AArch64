# 出了问题

## 安装和编译

| 现象 | 怎么办 |
|---|---|
| 提示“禁止运行脚本” | 在这个窗口里先运行 `Set-ExecutionPolicy -Scope Process Bypass -Force`，再运行原来的命令。只对这个窗口有效 |
| `No C++ build tools found` | 没有装 Visual Studio 2022 或 Build Tools 的“使用 C++ 的桌面开发”。装在特别的位置时，把 `WK_MSVC` 设成 `…\VC\Tools\MSVC\<版本号>`，`WK_WINSDK` 设成 `…\Windows Kits\10` |
| `cargo is not in PATH` | 没有装 [Rust](https://rustup.rs)。装好后打开新的 PowerShell 窗口 |
| `cmake` 或 `ninja is not in PATH` | 在 Visual Studio Installer 里加上“用于 Windows 的 C++ CMake 工具” |
| `git … failed; run this again when the network is there` | 从 GitHub 下载没有成功。网络好了再运行一次，已经下载好的不会重来 |
| 编译时内存不够、电脑很卡 | 先运行 `$env:CARGO_BUILD_JOBS = '2'`，再编译 |
| `SHA-256 mismatch` | 下载的系统不完整或被改过，再运行一次会重新下载 |
| `Python 3 is needed to unpack the archive` | 没有装 Python 3，或者它不在 PATH 里。微软商店装的不行，要从 python.org 安装并勾选加入 PATH，再打开新的 PowerShell 窗口 |

## 使用

| 现象 | 怎么办 |
|---|---|
| `exec /bin/sh failed (errno 2)` 或 `exec /bin/bash failed (errno 2)` | 第一次解压时中断了，或者 `.wkernel-symlinks.tsv` 被删了。[重来一遍](#重来一遍) |
| `exec ls failed (errno 2)` | 程序要写完整路径，例如 `/bin/ls` |
| 程序按 Ctrl+C 停不下来 | 有的程序自己不理会 Ctrl+C，关掉窗口。如果什么都停不下来，更新到最新版：2026-12-27 以前的版本从某些工具里启动时会这样 |
| Alpine 的 `vi` 退不出来 | 它不认 Esc，只能关掉窗口。改文件用 Windows 的编辑器 |
| 找不到域名 | 见[换了网络以后上不了网](../guide/network.md#换了网络以后上不了网) |
| 建文件时提示 `I/O error` | 名字里可能有 Windows 不允许的字符，见[文件名](../guide/files.md#文件名) |
| 装过的命令突然找不到了 | 可能是同一个系统开了两个窗口，符号链接的记录被盖掉了。[重来一遍](#重来一遍)，以后只开一个 |
| 程序提示 `Function not implemented` | 用到了没有实现的系统调用，见[能用什么，不能用什么](./works.md) |
| `apt-get` 很慢 | 是这样的，不是卡死。装 Python 3 和 vim 约两分半钟。想快就用 Alpine |

## 重来一遍

系统弄坏了的话，先退出它，把 `ubuntu\root` 等目录里要留的文件复制出来，再删掉整个 `ubuntu`（或 `alpine`）目录，下次运行会重新下载。**里面的软件和文件会全部丢失。**

## 报告问题

可以到 [GitHub](https://github.com/zhuzhi-09/wKernel-AArch64/issues) 上提，写清楚运行了什么命令、看到了什么；公开之前去掉个人信息。目前没有继续开发的计划，不一定会修。
