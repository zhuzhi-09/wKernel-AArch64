# 更新和卸载

## 更新

先退出所有打开的系统，然后：

```powershell
git pull
.\build.ps1
```

里面的软件和文件会保留。

里面的系统自己更新：Ubuntu 用 `apt-get update` 和 `apt-get upgrade`，Alpine 用 `apk upgrade -U`。这两种整体更新没有测试过，先把要紧的文件复制出来。

## 卸载

先退出所有打开的系统，再删掉整个 wKernel-AArch64 文件夹就行。没有在 Windows 里安装服务或驱动。**系统在里面的 `ubuntu` 和 `alpine` 目录，会一起删除**，要留的文件先复制出来。

不再需要 Rust 的话，在 Windows 的“设置”或用 `rustup self uninstall` 卸载；它是单独装的，和这个项目无关。

Windows 防火墙弹窗问过的话，还会留下名为 `wkernel` 的入站规则，可以在“高级安全 Windows Defender 防火墙”里手动删。
