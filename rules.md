# zx-stock-mini 项目目录结构说明

本项目为基于uniapp的小程序，接口采用thinkphp 8.0开发，数据库为MySQL，后台管理采用Vue实现。

## 目录结构

- `components/`：存放项目自定义的uniapp组件，如TabBar、业务条目、弹窗等。
- `pages/`：小程序的页面目录，按功能模块划分，如首页、登录、项目、运营、业务、供应管理、用户等。
- `uni_modules/`：uniapp官方/第三方模块，如uview-ui、uni-table、uni-icons等，便于功能扩展。
- `static/`：静态资源目录，包含图片、图标、背景等静态文件。
- `common/`：工具类脚本目录，主要用于存放通用方法、远程接口调用（如http.js）等工具类文件。
- `docs/`：需求说明文档及效果图存放目录。
- `.hbuilderx/`：HBuilderX编辑器相关配置。
- `App.vue`：uniapp应用入口文件。
- `main.js`：uniapp主入口脚本。
- `manifest.json`：项目配置文件，包含应用名称、平台配置等。
- `pages.json`：页面路由及窗口配置。
- `uni.scss`：全局样式文件。
- `index.html`：H5端入口页面。
- `uni.promisify.adaptor.js`：uniapp promise适配器。
- `.gitignore`：git忽略文件配置。

## 说明
- 代码结构清晰，便于维护和扩展。
- 仅需关注`components`、`pages`、`common`等业务相关目录，`uni_modules`和`static`为依赖和资源。
- 编译生成目录（如`unpackage/`、`dist/`）和依赖（如`node_modules/`）已在`.gitignore`中排除。 