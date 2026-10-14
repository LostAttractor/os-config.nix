# 仓库工作指南

## 项目结构

这是管理多台主机的 NixOS Flake 仓库，Home Manager 通过 NixOS 模块集成。

- `flake.nix`：依赖和输出入口；`flake.lock`：依赖版本锁定。
- `configuration.nix`：各主机共享的系统配置及模块导入。
- `modules/`、`programs/`、`packages/`：通用系统模块、程序配置和软件包集合。
- `platform/`：系统级桌面和外设配置，当前默认桌面为 GNOME。
- `specific/system-specific/`：主机专属配置。
- `specific/hardware-specific/`、`specific/architecture-specific/`：硬件和架构配置。
- `specific/general/`：可复用的硬件、驱动及功能配置。
- `specific/user-specific/`：用户相关的系统级配置。
- `home-manager.nix`、`user/home.nix`：Home Manager 接入和用户配置入口。
- `user/`：用户桌面、程序、服务和软件包；自定义软件包通常放在 `user/packages/<name>/`。
- `nixpkgs.nix`：Nixpkgs 配置及 overlays。
- `secrets/`：SOPS 加密数据和接入模块。
- `iso/`：独立的安装镜像 Flake。
- `scripts/`：部署和更新脚本。

`nixosConfigurations` 包含 `CADesktop`、`CALaptopG14`、`CALaptopR9000P`（`x86_64-linux`）以及 `CAAppleSilicon`（`aarch64-linux`）。

`CALaptopG14` 已退役，仅保留构建配置；SOPS 主机接收者仅保留 `CADesktop`，不再为 G14 添加接收者。OpenCode 使用本地用户配置，不通过 Nix 或 Home Manager 写入配置。

## 修改约定

- 修改前检查工作区状态，保留与任务无关的现有改动。
- 遵循相邻 Nix 文件的格式，通常使用两个空格缩进；避免无关的整文件格式化。
- 将配置放在对应的系统、用户、主机或硬件层级；新增模块后检查其导入链。
- 修改共享模块或软件包时考虑两种架构；仅支持某架构的软件包应有对应条件。
- 依赖更新应限定在任务需要的范围；不要为了普通配置修改顺带更新整个 `flake.lock`。
- 保留 `system.stateVersion` 和 `home.stateVersion`，除非任务明确涉及迁移。
- 密钥通过现有 SOPS 机制接入，避免将明文凭据写入仓库或 Nix store。

## 验证

按改动范围选择检查；纯文档修改无需构建系统。以下命令在仓库根目录运行，将 `<host>` 替换为目标主机名称：

```sh
# 检查补丁中的空白问题
git diff --check

# 求值目标主机的系统构建
nix eval --raw .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath

# 构建目标主机的系统，不激活
nix build .#nixosConfigurations.<host>.config.system.build.toplevel --no-link -L --keep-going
```

共享配置变动时检查受影响主机。跨架构构建需要相应构建环境；无法完成的验证应明确说明。当前根 Flake 未定义 `formatter` 或专用 `checks` 输出，不要假定存在 `nix fmt` 或完整测试套件。新增文件需要纳入 Git 跟踪，才能被 Git Flake 求值读取。

## 部署

推荐使用 `deploy-flake.sh switch -v -L --keep-going --no-reexec`，需要 `sudo`。在仓库根目录使用脚本的实际路径执行：

```sh
sudo ./scripts/deploy-flake.sh switch -v -L --keep-going --no-reexec
```

- 必须从仓库根目录执行：脚本使用 `rsync -rt --delete . /etc/nixos/` 同步当前目录，再调用 `nixos-rebuild`。
- 保留上述推荐参数；脚本会将参数传给 `nixos-rebuild`，并通过 `nom` 展示日志。
- `switch` 会激活系统配置；仅需验证时使用上面的求值或构建命令。
- 脚本使用管道且未启用 `pipefail`，不要仅凭脚本退出码判断部署成功，还应检查构建和激活结果。
- `scripts/update-deploy.sh` 会先更新依赖；普通部署直接使用 `scripts/deploy-flake.sh`。
