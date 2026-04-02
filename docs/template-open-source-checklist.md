# 模板开源与发布检查清单

## A. 代码与配置
1. 删除 IDE 配置目录：`.hbuilderx/.vscode/.idea/.cursor`。
2. 删除系统垃圾文件：`.DS_Store`。
3. 请求配置改为占位值：`config/request.js` 中 `baseURLMap`。
4. 检查 `manifest.json` 中 `appid` 与三方配置是否脱敏。
5. 检查仓库是否包含真实域名、账号、token、密钥。

## B. Git 历史
1. 删除旧仓库历史（移除 `.git`）。
2. 重新 `git init` 创建干净历史。
3. 首次提交仅包含模板基线内容。

## C. 法务与对外说明
1. 提供开源许可证：`LICENSE`。
2. 提供免责声明：`DISCLAIMER.md`。
3. 在 `README.md` 明确：
- 模板定位
- 不保证直接生产可用
- 接入方需自行完成安全与合规

## D. 复用约束（后续项目同样执行）
1. 新项目只在 `src/pages/dashboard` 与 `src/pages/examples` 扩展。
2. `pages/*` 仅允许兼容壳，不新增业务逻辑。
3. 请求和会话统一走 `src/core/request` 与 `src/core/auth`。
4. 发布前重复执行本清单。
