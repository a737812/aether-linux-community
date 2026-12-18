# 贡献指南（CONTRIBUTING）

## 提交规则

1. 每个包一个目录：`packages/<name>/`，`<name>` 仅小写字母、数字、`-`、`_`，且不与现有包重名。
2. **只提交源码**，不要提交 `.axp / .asp / .abc / .oat / .elf / 可执行文件`。CI 会用 Aether Linux 官方工具链现场构建。
3. 目录最小结构：

```
packages/<name>/
├── aether.appinfo     # 必须
├── app.a              # mode=bytecode 时必须有（Aether-C 源码）
├── main.c             # mode=native 时必须有（C 源码，使用 AGP 协议）
├── icon.png           # 可选（<= 64KB）
└── res/...            # 可选，资源文件
```

## aether.appinfo 字段

| 字段 | 必须 | 说明 |
|---|---|---|
| `type` | 是 | 固定 `application` |
| `id` | 是 | 反向域名风格，全局唯一，如 `org.geek.paint` |
| `name` | 是 | 英文显示名 |
| `version` | 是 | 语义化版本，如 `1.0.0` |
| `mode` | 是 | `bytecode` 或 `native` |
| `entry` | 是 | `bytecode` → `code/app.abc`；`native` → `code/app` |
| `category` | 是 | `Utility` / `Development` / `Game` / `Graphics` / `System` |
| `description` | 是 | 一句话英文描述 |
| `permissions` | 否 | 逗号分隔：`gui` `files` `net` `exec` |
| `terminal` | 否 | `1` 表示命令行应用 |

## 自动校验会做什么

`pr-check.yml` 会在 PR 上执行：

- `scripts/build-repo.sh`：用官方 `abcc` / `aet` 编译并打包所有 `packages/*` 到 `out/`，重建 `index.txt`；
- 检查包体积 ≤ 1 MiB；
- 检查 `packages/` 内没有预编译产物（`.axp/.asp/.abc/.oat/.elf` 以及含 ELF 头的文件）；
- 若校验失败，PR 变红并显示原因。

## 审核

- CODEOWNERS 会自动请求 `@a737812` 评审；
- 合并需要维护者 Approve；
- 合并后 `build-repo.yml` 自动重建包并发布到 `dist` 分支（`index.txt` + `*.axp` 平铺，远程源地址 `.../raw/dist`），随后所有用户 `aet update` 即可拉到你的包。Gitee 镜像同步 `dist` 内容。

## 语言与安全约定

- 不访问网络、不执行系统命令（`exec_cmd` 仅限终端类应用并需在 PR 中说明）；
- 不读写 `packages/` 之外的用户文件（`file_read`/`file_write` 仅限应用自己的说明范围内）；
- 恶意包、混淆源码、明显抄袭会直接关闭 PR。
