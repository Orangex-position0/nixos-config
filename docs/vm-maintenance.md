# NixOS 虚拟机维护

本页以 Apple Silicon Mac 上的 UTM/QEMU 客户机 `nixos-utm`（`aarch64-linux`）为准。它使用 Niri、Noctalia 和 SPICE。Windows 上的 VMware 客户机 `nixos-vmware`（`x86_64-linux`）使用 Niri 和 Clipway。

## 接入一台新虚拟机

1. 选择与客户机架构一致的 NixOS 安装镜像。复用当前 UTM 配置时，使用 `aarch64-linux` 和 UEFI。在 UTM 设置中启用剪贴板共享。
2. 在**新客户机**上安装 NixOS。安装并启动后，可运行 `nixos-generate-config --show-hardware-config` 查看该机的硬件配置。将生成的配置保存为 `machines/<name>/hardware-configuration.nix`，确认根分区、EFI 分区和 swap 与新机一致。
3. 参考 [UTM 主机入口](../machines/nixos-utm/default.nix) 建立 `machines/<name>/default.nix`。导入公共 [configuration.nix](../configuration.nix)、该机的硬件文件和所需的虚拟化模块，设置独立的主机名。保留新机安装时的 `system.stateVersion`。
4. 按该机的网络情况决定是否导入代理模块。[UTM 代理配置](../machines/nixos-utm/proxy.nix) 的地址来自当前 Mac，部署到别处时需重新确认。检查公共配置里的用户和 SSH 设置是否适合新机。
5. 在 [flake.nix](../flake.nix) 的 `nixosConfigurations` 中用 `mkNixosSystem` 注册主机。将 `system` 设为客户机架构，`machineModule` 指向 `./machines/<name>`。[lib/mksystem.nix](../lib/mksystem.nix) 会加载机器模块并传递 Flake inputs。将新增且被 Flake 引用的文件加入 Git，再执行验证。Niri 快捷键和 Ghostty 用户配置可从 [chezmoi 仓库](https://github.com/Orangex-position0/dotfiles) 单独部署。

[生成硬件配置](https://wiki.nixos.org/wiki/Nixos-generate-config) · [UTM 剪贴板共享](https://docs.getutm.app/settings-qemu/sharing/)

## 验证并部署

在客户机上执行以下命令。以现有的 `nixos-utm` 为例，新主机请替换输出名。

```bash
cd /etc/nixos
sudo -E make check
sudo -EH nixos-rebuild dry-activate --flake /etc/nixos#nixos-utm
```

如果客户机没有 GNU Make，按 [README 中的维护检查](../README.zh-CN.md#维护检查) 临时加载。第一步检查 Flake 并求值系统构建目标。第二步构建系统并列出激活时预计的服务变更。确认结果后才正式切换：

```bash
sudo -EH nixos-rebuild switch --flake /etc/nixos#nixos-utm
```

切换后按下列顺序检查：

| 检查项 | 通过标准 |
| --- | --- |
| 系统版本 | 在客户机用 `hostname` 和 `readlink /run/current-system` 确认主机名与当前系统路径。 |
| SSH | 从 Mac 新建一次连接并登录，避免只用旧的复用会话验证。 |
| 代理 | 在客户机用 `curl` 访问 HTTPS 站点。如果配置了代理，核对代理端点、CONNECT 和 HTTP 状态。 |
| Ghostty | 已部署 chezmoi 配置时，在 Niri 按 `Mod+T` 打开终端，检查它能显示并输入。 |
| 剪贴板 | 在 Ghostty 内复制一段测试文本，再粘贴到 Mac。收到相同文本才说明端到端链路可用。 |

可在客户机用下面的命令检查代理。启用代理时，`peer` 应对应预期的代理端点，`CONNECT` 和 `HTTP` 应为 200。

```bash
curl -fsS --max-time 15 -o /dev/null \
  -w 'peer=%{remote_ip}:%{remote_port} CONNECT=%{http_connect} HTTP=%{http_code}\n' \
  https://example.com/
```

## 接入整套桌面配置

先按上文完成新机的 Flake 验证和系统切换，再用普通用户登录 Niri。这个仓库提供系统依赖，chezmoi 部署 Ghostty、Niri 和 Rime 的用户配置。首次接入时，在虚拟机里运行：

```bash
chezmoi init https://github.com/Orangex-position0/dotfiles.git

targets=(
  "$HOME/.config/ghostty/config.ghostty"
  "$HOME/.config/niri/config.kdl"
  "$HOME/.local/share/fcitx5/rime/default.custom.yaml"
)
chezmoi diff "${targets[@]}"
```

确认预览后，在同一个终端运行：

```bash
chezmoi apply "$HOME/.chezmoiscripts/nixos-desktop-deps.sh" "${targets[@]}"
```

依赖检查仅在 NixOS 上运行，按 Ghostty、Niri 和 Rime 列出缺项，并指向相应的 NixOS 模块。它只输出提示，随后继续应用配置。运行完整的 `chezmoi apply` 时会自动执行检查；只应用指定文件时，像上面一样显式带上检查脚本。

切到 Fcitx5 的 Rime，在托盘菜单点「重新部署」。按 `Mod+T` 确认 Ghostty 能打开，在文本输入框输入 `nihk` 验证小鹤双拼，最后用 `F4` 切到雾凇全拼，输入 `nihao` 验证备用方案。两个方案都应能打出「你好」。

### 只使用其中一项

| 用户配置 | 依赖 |
| --- | --- |
| [Ghostty](https://github.com/Orangex-position0/dotfiles/blob/master/dot_config/ghostty/config.ghostty) | Ghostty、JetBrains Mono 和 LXGW WenKai Mono。UTM 上遇到 EGL 错误时，见下文的 [Ghostty 故障排查](#ghostty-打不开日志出现-egl-badmatch)。 |
| [Niri](https://github.com/Orangex-position0/dotfiles/blob/master/dot_config/niri/config.kdl) | Niri；`Mod+T` 需要 `ghostty` 在 `PATH` 中。`Ctrl+Space` 打开 Vicinae，锁屏和面板快捷键分别调用 swaylock 和 Noctalia。 |
| [Rime](https://github.com/Orangex-position0/dotfiles/blob/master/dot_local/share/fcitx5/rime/default.custom.yaml) | Fcitx5、`fcitx5-rime` 和 `rime-ice`，由 [输入法模块](../modules/desktop/input-method.nix) 提供；应用后在 Rime 中重新部署。 |

## 回滚

- **系统能启动，但新配置有问题**。保留 UTM 控制台，先用 `sudo nixos-rebuild list-generations` 核对上一代；确认是要恢复的版本后，运行 `sudo nixos-rebuild switch --rollback`。尤其是 SSH 故障时，从虚拟机控制台执行。
- **新系统无法正常启动**。在 UTM 控制台重启，从 systemd-boot 菜单选一代已知可用的 NixOS。启动后复查 SSH、代理和桌面。
- **需要恢复虚拟磁盘或文件数据**。先保留仍需的文件，再考虑可用的虚拟机快照或备份。NixOS generation 回滚只恢复系统配置，`/etc/nixos` 的工作区、用户文件和 chezmoi 部署属于各自的恢复范围。恢复后先修正工作区中的问题，再重新构建。

[NixOS 回滚与 generation 查询](https://wiki.nixos.org/wiki/Nixos-rebuild#Rolling_back_to_a_specific_generation)

## UTM 已知问题

### Mac 上 SSH 在认证前超时

先在 UTM 控制台运行 `ip -brief -4 addr` 和 `systemctl status sshd --no-pager`，确认客户机 IP 和 SSH 服务。然后在 Mac 用 `route -n get "$VM_IP"` 查看路由（先将 `VM_IP` 设为客户机的实际 IP）。

这台 Mac 曾将客户机流量送入 `utun`，SSH 在密码提示前就超时。确认本机的 UTM 网桥为 `bridge100` 后，可以只为这次连接指定网桥。将 `VM_USER` 设为客户机用户名；在其他 Mac 上用其实际网桥名替换 `bridge100`。

```bash
ssh -o 'ProxyCommand=/usr/bin/nc -b bridge100 %h %p' "$VM_USER@$VM_IP"
```

该命令保留 SSH 的主机密钥校验。若校验失败，先通过客户机控制台核对指纹。

### Ghostty 打不开，日志出现 EGL BadMatch

当前 UTM 虚拟显卡在默认渲染下无法创建 Ghostty 所需的 EGL 上下文。仓库在 [UTM 主机入口](../machines/nixos-utm/default.nix) 给 UTM 版 Ghostty 单独设置 `LIBGL_ALWAYS_SOFTWARE=1`。若迁移虚拟机或更换显示设备，先重测默认渲染，再决定是否沿用这个设置。

### Mac 收不到客户机剪贴板

在 Niri 会话中核对两个服务，再测试一次 Ghostty 到 Mac 的复制：

```bash
systemctl is-active spice-vdagentd.service
systemctl --user is-active clipferry.service
```

`clipferry` 在 [UTM 虚拟化模块](../modules/virtualization/utm.nix) 中定义，负责 Wayland 与 X11 的桥接；SPICE 负责客户机与 Mac 的交换。首次切换后，如果已登录的 Niri 会话中服务仍为 `inactive`，可运行 `systemctl --user start clipferry.service`，然后重测。若 X11 应用能复制到 Mac、Wayland 应用不能，优先检查 `clipferry`；若两者都失败，再检查 UTM 的剪贴板共享、SPICE 服务和客户机桌面会话。可用 `journalctl --user -u clipferry.service -n 30 --no-pager` 查看用户服务日志。

## Windows + VMware 验证

- 已验证 UEFI 启动、Niri 登录，以及重启后通过 Windows 上的 Clash Verge 访问 HTTPS。
- VMware 的「客户机隔离」启用复制粘贴后，在 Niri 会话中运行 `systemctl --user is-active clipway.service`。服务正常时，从 Windows 复制一段纯文本到 Ghostty，再复制另一段文本到 Windows，分别验证两个方向。
- 仓库中的 `make check NIXOS_HOST=nixos-vmware` 用于求值系统配置。更新 VMware 或 Clipway 后，在客户机里重新验证 Niri 和剪贴板。
