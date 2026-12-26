---
lastUpdated: false
editLink: false
---

# 原理

<!--@include: ../../README.md#how-->

## 和别的做法比

| | 怎么运行 Linux 程序 |
|---|---|
| wKernel-AArch64 | 普通程序。arm64 指令翻译成 x86_64 的，自己回答系统调用 |
| [wKernel64](https://zhuzhi-09.github.io/wKernel64/more/how) | 普通程序，自己回答系统调用。只运行 x86_64 的，所以多数指令不用翻译 |
| QEMU 虚拟机 | 模拟一整台 arm64 电脑，里面是真的 Linux 内核。慢，但是完整 |
| QEMU 用户模式 | 同样只翻译程序，但系统调用要交给真的 Linux 内核，所以不能直接在 Windows 上用 |

## 源码里为什么有安卓的东西

<!--@include: ../../README.md#android-->
