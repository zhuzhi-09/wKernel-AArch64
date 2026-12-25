# wKernel-AArch64

*Runs arm64 Linux programs and small distributions (tested: Alpine, Ubuntu 24.04) on x86_64 Windows, as an ordinary program: no WSL, no virtual machine, no driver, no administrator rights. The code is translated by the [dynarmic](https://github.com/azahar-emu/dynarmic) JIT, the Linux system calls are our own (Rust). Experimental, not a sandbox, and no longer the focus: for x86_64 Linux see the faster [wKernel64](https://github.com/zhuzhi-09/wKernel64).*

在 x86_64 的 Windows 上运行 arm64 的 Linux 程序和小型发行版。它只是一个普通的 exe：不用 WSL，不用虚拟机，不装驱动，不要管理员权限。在 Alpine 3.25 和 Ubuntu 24.04（都是 arm64）上测试过。

> **只是想在 Windows 上用 Linux？请用 [wKernel64](https://github.com/zhuzhi-09/wKernel64)。** 它运行 x86_64 的发行版，日常命令快 1.8–6.3 倍，功能也多得多，现在的开发都在那边。这个仓库适合必须运行 arm64 程序，或者想看看这种做法的人；目前没有继续开发的计划。

> ⚠️ **它不是沙箱。** 里面的程序以你的 Windows 用户身份运行，那里的 `root` 只是一个数字。不要用它运行不信任的程序。

## 快速开始

需要：

- 64 位 Windows（只在 Windows 11 上测试过）
- [Rust](https://rustup.rs)（x86_64-pc-windows-msvc）
- Visual Studio 2022 或它的 Build Tools，勾选“使用 C++ 的桌面开发”（含 Windows SDK 和 CMake）
- git、Python 3，都要在 PATH 里

```powershell
git clone https://github.com/zhuzhi-09/wKernel-AArch64.git
cd wKernel-AArch64
.\alpine.ps1        # 或者 .\ubuntu.ps1
```

第一次会自动下载 dynarmic 和 Boost 头文件并编译（要几分钟），再从官网下载系统（核对 SHA-256），解压到 `alpine\` 或 `ubuntu\`。之后运行同一条命令，直接进入 shell。

```powershell
.\alpine.ps1 /bin/sh -c "uname -a"                        # 运行一条命令
.\target\release\wkernel.exe --rootfs D:\别的根目录 /bin/sh   # 直接用程序
```

如果提示脚本被禁止运行，用 `powershell -ExecutionPolicy Bypass -File .\alpine.ps1`。如果找不到编译器，见 [build.ps1](build.ps1) 开头的说明。

## 能用的

- 进程：`fork`、`execve`、管道、`kill`；线程：futex、每个线程一个 dynarmic 核，真正并行。
- 文件、符号链接、`/proc` 和 `/dev` 的常用部分，共享文件映射（写回文件）。
- TCP、UDP、epoll、DNS（用 Windows 的 DNS 服务器）。
- Alpine 的 `apk add`、Ubuntu 的 `apt-get install` 和 `remove`，都装过 jq。`apt-get update` 比较慢。

## 速度

同一台机器上，各取 3 次中最快的，单位毫秒（2026-12-23）。对比的是 wKernel64 运行同版本的 x86_64 Ubuntu：

| | wKernel-AArch64 | wKernel64（x86_64） | |
|---|---:|---:|---:|
| bash 循环 30 万次 | 3227 | 1239 | 2.6 倍 |
| perl 循环 300 万次 | 674 | 190 | 3.5 倍 |
| sha256sum，64 MB | 701 | 112 | 6.3 倍 |
| gzip，8 MB 文本 | 716 | 274 | 2.6 倍 |
| sort，40 万行 | 1108 | 306 | 3.6 倍 |
| 启动一个程序 | 55 | 27 | 2.1 倍 |
| 20 次 fork | 620 | 240 | 2.6 倍 |

## 原理

- **一个 Windows 进程**装下所有 Linux 进程；每个 Linux 进程有自己的一块地址空间，每个线程是一个 Windows 线程加一个 dynarmic 核（`src/dynarmic_cpu.rs`、`dynarmic/shim.cpp`）。
- 程序执行 `svc #0` 时停下来，由 `src/wkernel/` 里的 Rust 代码完成系统调用。`fork` 复制地址空间。
- `dynarmic/patches/` 是我们对 dynarmic 的改动：每个核少占内存、编译快一些、Windows 内存不足时不整体崩溃。`build.ps1` 会自动打上。

## 不能用的和已知的问题

- 没有内核模块、`ptrace`、systemd 和图形界面；不支持 32 位 arm 程序。
- 没有作业控制：Ctrl+Z、`fg`、`bg` 和停止、继续类的信号不起作用。`timeout` 命令不起作用，因为没有定时器信号。
- 没有伪终端，也没有 inotify。
- 被信号杀死的进程，父进程看到的是普通的退出码（128 + 信号编号）。
- `EPOLLET` 按水平触发处理。同一文件的两个共享映射，在写回之前互相看不到修改。
- 没有组播、原始套接字和 `recvmmsg`。
- 文件权限和属主不保存。文件的扩展属性只能读到“没有”。
- Ctrl+C 会发给前台进程，但只写了代码，没有在真的控制台里试过。

## 测试

```powershell
.\build.ps1 test      # 单元测试
.\tests\run.ps1       # 在 alpine\、ubuntu\ 里跑；没有的跳过
```

设置了 `WK_NDK`（安卓 NDK 的目录，用来编译静态的 arm64 Linux 程序）时，会多跑一组 socket 和文件映射的测试。

## 源码里为什么有安卓的东西

它是从 [apk2win](https://github.com/zhuzhi-09/apk2win)（在 Windows 上运行安卓应用）里拆出来的。那边曾经用它启动 arm64 的安卓 11，后来换成了更快的 x86_64 路线。`src/wkernel/` 里的 `binder.rs`、`gpu.rs`、`fb.rs`、`props.rs`、`snapshot.rs` 和 `src/gl_sigs.rs` 是为安卓写的，运行普通 Linux 时用不到；它们和公共部分交织在一起，所以一起保留。安卓系统和它的安装方法不在这个仓库里。

拆出来之前的提交历史都保留着，早期提交里还有 apk2win 更早一条路线的代码（JNI、libc 模拟，以及可选的 Unicorn 后端），现在的代码里没有这些。

## 许可证

[Apache License 2.0](LICENSE)。第三方组件见 [NOTICE](NOTICE)。Ubuntu 是 Canonical Ltd. 的商标，Alpine Linux 是它的开发者的项目，本项目和它们都没有关系。
