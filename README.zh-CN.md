# NixOS 配置

[English](README.md)

这是一套使用 Niri 和 Noctalia 的个人 NixOS Flake，可供希望跨主机复用桌面和开发模块、独立管理每台主机的硬件与网络设置的读者参考。

**已验证的主机**包括 `nixos-utm` 和 `nixos-vmware`。UTM 主机运行在 Apple Silicon macOS 上，架构为 `aarch64-linux`，已验证 Flake 检查、模拟激活、系统切换、SSH 和通过 Mac 上的 Clash Verge 访问 HTTPS。VMware 主机运行在 Windows 上，架构为 `x86_64-linux`，已验证启动、Niri、重启后通过 Windows 上的 Clash Verge 访问 HTTPS，以及通过 Clipway 双向复制纯文本。

## 从哪里读起

| 路径 | 职责 |
| --- | --- |
| [`flake.nix`](flake.nix) 和 [`flake.lock`](flake.lock) | 主机注册、固定依赖版本和 Noctalia Cachix 设置 |
| [`lib/mksystem.nix`](lib/mksystem.nix) | 根据架构和机器模块组装 NixOS 系统，并向模块传递 Flake inputs |
| [`machines/nixos-vmware/default.nix`](machines/nixos-vmware/default.nix) | VMware 主机名、代理和虚拟机集成配置 |
| [`machines/nixos-utm/default.nix`](machines/nixos-utm/default.nix) | UTM 主机名和模块导入 |
| [`machines/nixos-utm/hardware-configuration.nix`](machines/nixos-utm/hardware-configuration.nix) 和 [`machines/nixos-utm/proxy.nix`](machines/nixos-utm/proxy.nix) | UTM 客户机的磁盘、硬件配置和代理 |
| [`configuration.nix`](configuration.nix) 和 [`modules/default.nix`](modules/default.nix) | 公共系统设置和模块入口 |
| [`modules/desktop/`](modules/desktop/)、[`modules/dev/`](modules/dev/) 和 [`modules/networking/`](modules/networking/) | 桌面和输入法、开发工具以及 NetworkManager |
| [`modules/noctalia.nix`](modules/noctalia.nix) 和 [`modules/virtualization/utm.nix`](modules/virtualization/utm.nix) | Noctalia 和 UTM 客户机集成，包括 Niri 会话的剪贴板桥接 |

## 适配到自己的机器

1. 从已安装的 NixOS 开始，使用在自己机器上生成的硬件配置，并在部署前检查引导设置。仓库中的 UTM 硬件文件记录了原客户机的磁盘 UUID。
2. 检查 `configuration.nix` 中的用户和 SSH 设置。当前配置启用了 SSH 密码登录。将本仓库用于已有系统时，保留该系统的 `system.stateVersion`。
3. 检查主机的代理模块。UTM 配置中的 `http://192.168.64.1:7897` 是作者的 macOS Clash Verge 地址。换成客户机能访问的地址，或在主机无需代理时去掉该模块导入。
4. 在求值 Git 仓库里的 Flake 前，把新增的 Nix 文件加入 Git。

## 验证与部署

在 NixOS 客户机中运行以下命令。命令假设配置位于 `/etc/nixos`，并使用 `nixos-utm` 输出。部署新主机时，替换为对应的输出名称。

```bash
sudo -E nix flake show /etc/nixos
sudo -EH nixos-rebuild dry-activate --flake /etc/nixos#nixos-utm
```

第一条命令会列出 `nixosConfigurations.nixos-utm`。第二条构建系统并预览激活操作。检查预览后，运行下面的命令应用配置。

```bash
sudo -EH nixos-rebuild switch --flake /etc/nixos#nixos-utm
```

在 UTM 主机中，Niri 用户会话会启动 `clipferry`，桥接 Wayland 和 X11。SPICE 负责与 macOS 交换剪贴板。

远程切换后，重新建立一次 SSH 连接。如果主机使用代理，再从客户机里发起一次 HTTPS 请求。

两台 NixOS 主机都通过共享开发模块安装 Zed。编辑器设置和快捷键由 chezmoi 从 [dotfiles 仓库](https://github.com/Orangex-position0/dotfiles)部署。

用 chezmoi 应用 Niri 配置后，按 `Ctrl+Space` 打开 Vicinae。

两台 NixOS 主机都通过 Nixpkgs 安装官方 ChatGPT Desktop。在应用启动器中打开 ChatGPT 并登录即可使用。

## 维护检查

确认已安装 GNU Make，然后在仓库根目录运行：

```bash
make check
```

该目标会运行 `nix flake check --no-build`，并求值 `nixos-utm` 的系统构建表达式。检查 VMware 时，运行 `make check NIXOS_HOST=nixos-vmware`。GitHub Actions 在对应架构的 runner 上分别求值两台主机。如果 `/etc/nixos` 由 root 拥有，请用 `sudo -E make check`。

如果虚拟机还没有 GNU Make，可在 `/etc/nixos` 运行 `sudo -E nix shell --no-write-lock-file --inputs-from . nixpkgs#gnumake -c make check`，临时使用锁定版本里的工具。

这项检查保留锁文件和当前运行的系统。需要构建系统并预览激活变更时，继续使用上面的模拟激活命令。

[虚拟机维护指南](docs/vm-maintenance.md)包含新机接入、切换后验证、回滚和 UTM 故障排查。

## 新增主机

创建 `machines/<name>/default.nix`，导入公共 `configuration.nix`、新客户机的硬件文件，以及需要的虚拟化或代理模块。在 `flake.nix` 的 `nixosConfigurations` 下用 `mkNixosSystem` 注册主机。将 `system` 设为客户机架构，`machineModule` 指向该主机的目录。将客户机专属设置放进对应主机的导入链。

修改仓库时，参见 [AGENTS.md](AGENTS.md) 了解模块边界和验收步骤。如发现凭据泄露，请私下联系维护者。

## 许可证

本仓库采用 [MIT 许可证](LICENSE)。
