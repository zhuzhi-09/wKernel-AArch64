# 和 Windows 交换文件

## 从 Windows 看里面的文件

整个系统就是 wKernel-AArch64 文件夹里的 `ubuntu` 或 `alpine` 目录，用资源管理器可以直接打开：

| 里面 | Windows 上 |
|---|---|
| `/root`（主目录） | `ubuntu\root` 或 `alpine\root` |
| `/tmp` | `ubuntu\tmp` 或 `alpine\tmp` |

把文件复制进去，里面马上能看到；反过来也一样。

> [!WARNING]
> **系统目录里的文件，只看不改。** 用 Windows 的程序改 `etc`、`usr` 里的东西，可能把换行符改成 Windows 的，让程序出错。放文件用 `root` 或 `tmp`。

在 Windows 上写 Linux 脚本时，换行符要选 LF，不是 CRLF。

## 从里面看 Windows 的文件

没有 WSL 里 `/mnt/c` 那样的入口，要用的文件先复制进来。

## 文件名

- **不分大小写。** `Foo` 和 `foo` 是同一个文件，后写的会盖掉先写的，不会提示。有这种文件的源码（例如 Linux 内核）不能在里面解开。
- 不能有 `?`、`*`、`<`、`>`、`|`、双引号，会提示 `I/O error`。冒号可以，在 Windows 上会显示成别的样子。
- 中文和空格可以。

## 权限

权限和属主不保存。`chmod`、`chown` 不报错，但是没有效果：`chmod 600` 以后再看还是老样子。所以 SSH 这类会检查密钥权限的程序可能拒绝工作。

脚本第一行写了 `#!` 就能直接运行，不用 `chmod +x`。

## 符号链接

符号链接记在系统目录的 `.wkernel-symlinks.tsv` 里，在 Windows 上看不到。

- **不要删、也不要改这个文件。** 删了就启动不了，会提示 `exec /bin/sh failed (errno 2)`，而且不会自动修复。
- **含有符号链接的文件夹不要移动或改名**，在 Windows 上和在里面用 `mv` 都不行，链接不会跟着走。Python 的 venv、`node_modules` 都有链接，换地方时重新建一个。
- 要拿到 Windows 上，先在里面用 `tar` 打包。
