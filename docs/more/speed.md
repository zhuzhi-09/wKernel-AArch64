---
lastUpdated: false
editLink: false
---

# 速度

<!--@include: ../../README.md#speed-->

慢的主要原因是每条 arm64 指令都要翻译成 x86_64 的，程序每次启动还要从头翻译一遍。wKernel64 运行的本来就是 x86_64 的程序，多数指令原样执行。
