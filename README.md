# Aether Linux 极客仓库（aether-linux-community）

Aether Linux 的**社区/极客包仓库**。任何人都可以提交自己的 `.axp` / `.asp` 源码包，经 GitHub PR + Actions 自动审核、构建后进入本仓库的远程源（`index.txt` + 包文件），所有 Aether Linux 用户都能 `aet install <name>` 拉到。

- 远程源地址（已写入 Aether Linux 0.2.0 的默认配置之外，可手动添加）：
  - `https://raw.githubusercontent.com/a737812/aether-linux-community/dist`
  - `https://gitee.com/geeksy/aether-linux-community/raw/master`（镜像，待同步）

## 怎么用

在 Aether Linux 0.2.0+ 中：

```sh
# 把社区源加入 /etc/aether/repo.conf（追加一行 URL）后：
aet update
aet search paint
aet install geek-paint
```

或直接安装 URL：
```sh
aet install https://raw.githubusercontent.com/a737812/aether-linux-community/dist/geek-paint.axp
```

## 怎么贡献一个包

1. Fork 本仓库，在 `packages/<你的包名>/` 下新建目录；
2. 写 `aether.appinfo`（必填：`type=application`、`id`、`name`、`version`、`mode`、`entry`、`category`、`description`）；
3. 按模式提交**源码**（不接受预编译二进制）：
   - `mode=bytecode` → 提交 `app.a`（Aether-C 源码，由 CI 用 `abcc` 编译成 `code/app.abc`）
   - `mode=native` → 提交 `main.c`（C 源码，CI 用 gcc 链接 AGP 客户端编译成 `code/app`）
4. 可选：`icon.png`、`res/` 资源目录；
5. 提 PR —— 见 [CONTRIBUTING.md](CONTRIBUTING.md)，PR 会触发 `PR check` 自动校验。

## 审核与发布流程（GitHub 原生机制）

- **PR 校验**（`.github/workflows/pr-check.yml`）：克隆 `aether-linux` 主仓构建工具链（`abcc`、`aet`），用 `scripts/build-repo.sh` 真正编译每个包并打包，检查字段、体积（≤1 MiB）、禁止在 `packages/` 提交 `.axp/.asp/.abc/.oat/.elf` 等预编译产物；检查失败直接红灯。
- **人工审核**：CODEOWNERS（`@a737812`）自动请求评审，合并需 1 位维护者 Approve（如分支保护开启）。
- **合并即发布**（`.github/workflows/build-repo.yml`）：push 到 `main` 后自动重建 `out/*.axp` 与根目录 `index.txt`（格式 `name|kind|version|description|filename|sha256`）并提交，机器人账号 `aether-bot`。
- 校验规则与字段说明见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 示例

`packages/geek-paint` —— 一个用鼠标画画的 AetherRT 字节码 GUI 应用（`app.a` + `aether.appinfo`），将在合并后发布到 `dist` 分支（`geek-paint.axp` + `index.txt`）。

## 许可

仓库脚本与示例以 Apache-2.0 提供；各包版权归其提交者所有。
