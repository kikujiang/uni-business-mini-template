# 模板开发规范（冻结版）

> 本规范对应当前最小模板版本。
> 新项目开发只在 `src/pages/dashboard` 与 `src/pages/examples` 扩展。

## 1. 路由与目录规则
1. 主路由只放 `src/pages/**`。
2. `pages/*` 仅保留兼容桥接壳，不承载新业务。
3. 非最小闭环页面已从模板删除，不再恢复到主路由。

## 2. 请求层规则
1. 统一使用：`src/core/request/index.js`。
2. 推荐使用：`http.request(apiPath, method, data, options)`。
3. 禁止新增页面继续使用历史 `send` 回调风格。
4. 页面必须处理 loading、空态、失败提示。

## 3. 会话层规则
1. 统一使用：`src/core/auth/session.js`。
2. 标准 API：`getSession/getUser/isLoggedIn/setSession/clearSession`。
3. 禁止在页面写 `uid/token/store_id` 魔法兜底。

## 4. 页面范式规则
### list
- 必备：搜索、筛选、空态、跳详情。
- 示例：`src/pages/examples/list-advanced.vue`

### detail
- 必备：详情区、明细区、操作/状态流。
- 示例：`src/pages/examples/detail-with-actions.vue`

### form
- 必备：新增/编辑双模式、校验、提交反馈。
- 示例：`src/pages/examples/form-editable.vue`

### scan
- 必备：扫码、列表汇总、提交、详情承接。
- 示例：`src/pages/examples/inout-scan-list.vue` + `src/pages/examples/scan-detail.vue`

## 5. 兼容层策略
1. `common/*` 保留为桥接层，避免一次性断链。
2. 新代码不直接依赖 `common/*`。
3. 后续收口可按项目节奏逐步移除桥接。

## 6. 敏感信息与配置
1. `manifest.json` 中 `appid` 等必须为占位或目标环境值。
2. 请求域名统一在配置层维护，不写死在页面。
3. 仓库中禁止提交真实账号、token、密钥。

## 7. 归档与删除清单（本版本）
已删除所有不属于最小模板闭环的历史业务页。
保留的 `pages/*` 文件仅用于兼容旧路径跳转。

## 8. 新项目复制步骤
1. 复制本模板仓库。
2. 替换 `manifest.json` 与请求配置。
3. 基于 `dashboard + examples` 复制页面骨架。
4. 替换接口与字段映射。
5. 最后再进行业务文案与视觉定制。

## 9. 开源发布要求（统一标准）
1. 必须保留 `LICENSE` 与 `DISCLAIMER.md`。
2. 对外发布前必须执行 `docs/template-open-source-checklist.md`。
3. 每个新项目都执行相同要求：清理 IDE 文件、脱敏配置、移除旧 Git 历史后重新初始化仓库。
