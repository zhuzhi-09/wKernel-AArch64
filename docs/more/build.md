---
lastUpdated: false
editLink: false
---

# 编译和测试

## 编译

`ubuntu.ps1` 和 `alpine.ps1` 第一次运行时会自动编译。改了源码以后，先退出所有打开的系统（否则 exe 被占用，写不进去），再运行：

```powershell
.\build.ps1
```

结果是 `target\release\wkernel.exe`。`deps` 目录里是下载来的 dynarmic 和 Boost，已经打好补丁；删掉它，下次编译会重新下载。

## 测试

<!--@include: ../../README.md#tests-->

`tests\run.ps1` 在你平时用的 `ubuntu` 和 `alpine` 里进行，会在它们的 `/tmp` 里建立、删除文件。运行之前先退出它们。
