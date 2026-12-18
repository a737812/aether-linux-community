## 提交的包

- 包目录：`packages/`
- 类型：`bytecode`（`app.a`）/ `native`（`main.c`）
- 模式（mode）：

## 自检清单

- [ ] 只提交源码（无 `.axp/.asp/.abc/.oat/.elf` 等预编译产物）
- [ ] `aether.appinfo` 必填字段齐全（`type/id/name/version/mode/entry/category/description`）
- [ ] `id` 全局唯一，不与其他包冲突
- [ ] 包体积不超过 1 MiB
- [ ] 已在本地用 `abcc` + `aet build` 验证能构建通过
- [ ] 包功能说明已写入本 PR 描述
