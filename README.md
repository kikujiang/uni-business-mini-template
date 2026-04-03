# uni-business-mini-template

## 项目定位
这是一个 **UniApp 纯业务型小程序最小模板**，用于快速复用：
- 登录与会话
- 工作台入口
- list / detail / form 页面范式
- 扫码与上传示例能力

> 本仓库是模板，不是业务成品。

## 开源许可与免责声明
- 许可证：`LICENSE`（MIT）
- 免责声明：`DISCLAIMER.md`

使用前请先阅读免责声明，并自行完成安全、合规与生产化改造。

## 最小目录
```text
src/
  core/
    request/
    auth/
    storage/
  pages/
    auth/login.vue
    dashboard/index.vue
    examples/
      list-advanced.vue
      detail-with-actions.vue
      form-editable.vue
      usage-stat-advanced.vue
      inout-scan-list.vue
      scan-detail.vue
      settings-basic.vue
      address-list-manage.vue
pages/  # 仅兼容桥接壳（不新增业务）
```

## 最小模板路由
主路由以 `src/pages/**` 为准：
1. `src/pages/auth/login`
2. `src/pages/dashboard/index`
3. `src/pages/examples/list-advanced`
4. `src/pages/examples/detail-with-actions`
5. `src/pages/examples/form-editable`
6. `src/pages/examples/usage-stat-advanced`
7. `src/pages/examples/inout-scan-list`
8. `src/pages/examples/scan-detail`
9. `src/pages/examples/settings-basic`
10. `src/pages/examples/address-list-manage`

## 配置方式（baseURL 可直接替换）
请求配置统一在：`config/request.js`

默认使用占位值：
- `__API_BASE_URL_LOCAL__`
- `__API_BASE_URL_TEST__`
- `__API_BASE_URL_STAGING__`
- `__API_BASE_URL_PROD__`

你只需替换这些占位值即可。

## 扩展规则（新项目必须遵守）
1. 只在 `src/pages/dashboard` 与 `src/pages/examples` 扩展页面。
2. `pages/*` 仅保留兼容壳，不承载新业务逻辑。
3. 请求统一走 `src/core/request`。
4. 会话统一走 `src/core/auth`。

## 发布前检查
请执行：`docs/template-open-source-checklist.md`

## 维护说明

本项目为个人长期维护的公开模板仓库，主要用于个人技术沉淀与后续项目复用。

- 欢迎提出 issue 和改进建议
- 欢迎基于本仓库进行二次开发
- 当前以个人维护节奏为主，不承诺对所有需求和 PR 及时响应
- 是否采纳优化建议，将根据项目方向与维护成本综合评估

## 最近更新

- 2026-04-02：补齐模板维护规范（Issue/PR 模板、CHANGELOG）

## 下个版本计划

- 统一示例页面数据与接口 mock 说明
- 增加环境配置与发布前检查文档
- 优化模板初始化体验（最少配置可运行）

## 任务入口

- 功能建议：使用 `Feature request`
- 缺陷反馈：使用 `Bug report`
- 代码合并：按 `Pull Request Template` 提交
