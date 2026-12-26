# 网络

不用设置就能上网。它和 Windows 共用地址和端口：在里面开一个网页服务，Windows 的浏览器用 `http://127.0.0.1:端口` 就能打开。例如装好 Python 以后：

```bash
python3 -m http.server 8000 -b 127.0.0.1
```

这时用 Windows 的浏览器打开 `http://127.0.0.1:8000`。要停下它，只能关掉窗口：Ctrl+C 对它不起作用。

- 服务监听所有地址（`0.0.0.0`）时，**局域网里的其他电脑也可能连得上**，要看 Windows 防火墙是否允许。只给自己用的服务，让它监听 `127.0.0.1`。
- 不要让 Windows 和里面的程序用同一个端口。
- 没有 `ping`、组播和原始套接字。检查网络是否通，用 `wget` 或 `apt-get update`。

## 换了网络以后上不了网

DNS 服务器只在第一次启动时从 Windows 抄进 `/etc/resolv.conf`，之后不会再变。换了网络、开关了 VPN 以后，如果提示找不到域名，就删掉这个文件，下次启动会重新抄：

```powershell
Remove-Item .\ubuntu\etc\resolv.conf
.\ubuntu.ps1
```

用 Alpine 的把 `ubuntu` 换成 `alpine`。想用自己的 DNS，直接改这个文件，不会被改回去。
