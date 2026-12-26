---
layout: home
title: 使用手册
titleTemplate: wKernel-AArch64
hero:
  name: wKernel-AArch64
  text: 在 x86 的 Windows 上运行 arm64 Linux 程序
  tagline: 一个普通的 exe。不用 WSL，不用虚拟机，不装驱动，不要管理员权限。
  image:
    src: /hero.svg
    alt: 一个终端窗口，arm64 的 Alpine 里 fastfetch 的输出
  actions:
    - theme: brand
      text: 快速开始
      link: /guide/start
    - theme: alt
      text: 能用什么
      link: /help/works
    - theme: alt
      text: 原理
      link: /more/how
features:
  - title: 官网的 arm64 系统
    details: 直接用官网的 Ubuntu Base 24.04 和 Alpine 3.25，程序不用改，也不用重新编译。别的软件用 apt 或 apk 装。
  - title: 边运行边翻译
    details: arm64 的指令由 dynarmic 翻译成 x86_64 的再执行，每个线程一个核，真正并行。系统调用由自己写的 Rust 代码回答。
  - title: 文件就在旁边
    details: 整个系统是一个普通文件夹，用资源管理器就能放进、取出文件。
---

> [!IMPORTANT]
> **只是想在 Windows 上用 Linux？请用 [wKernel64](https://zhuzhi-09.github.io/wKernel64/)。** 它运行 x86_64 的发行版，日常命令快 1.8–6.3 倍，功能也多得多。这里适合必须运行 arm64 程序，或者想看看这种做法的人，目前没有继续开发的计划。

> [!WARNING]
> **这是实验项目，不是沙箱。** 里面的程序以你的 Windows 用户身份运行，不要用它运行不信任的程序。
>
> 目前没有现成的 exe 可以下载，第一次运行时会在你的电脑上编译，要先装好 Rust、Visual Studio 2022 的 C++ 工具、git 和 Python 3，见[快速开始](./guide/start.md)。
