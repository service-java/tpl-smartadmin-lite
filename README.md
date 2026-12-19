# tpl-smartadmin-lite

SmartAdmin 3.0.0 单体双版本全前端模板，由 `ruoyi-boom` 拆出的独立仓。目录平铺，模块名 = Maven `artifactId`，与源仓一致。

## 构成

- 聚合：`pom-smartadmin.xml`（JDK 17）、`pom-smartadmin-boot2.xml`（JDK 8）
- 后端模块 4 个，见各目录
- 前端：`tpl-vue3-admin-smartadmin-js`、`tpl-vue3-admin-smartadmin-ts`、`tpl-vue3-uniapp-smartadmin`（保留原目录名与 `@boom/<目录名>` 包名）
- 建库脚本：`sql/`；辅助脚本：`bin/`

## 依赖

- 库：smart_admin_v3
- 中间件：MySQL / Redis（本地开发无口令）
- 端口：JDK17 版 12300；JDK8 版 12301

## 构建

```bash
JAVA_HOME=<JDK 17 路径> mvn -f pom-smartadmin.xml clean package -DskipTests -B
JAVA_HOME=<JDK 8 路径> mvn -f pom-smartadmin-boot2.xml clean package -DskipTests -B
```

## 起服务

1. 起 MySQL，建 `smart_admin_v3` 库并导入 `sql/smartadmin/smart_admin_v3.sql`；起 Redis（默认 `127.0.0.1:6379`，无口令）。
2. 注入环境变量：`set -a; . env/dev.env; set +a`（模板见 `env/.env.example`，真实值不进库）。
3. 启动顺序：按需启动任一版：srv-jdk17-boot3-smartadmin-admin（12300，JDK17）或 srv-jdk8-boot2-smartadmin-admin（12301，JDK8）。

## 说明

- 两版聚合分别用 JDK17 / JDK8 构建：`mvn -f pom-smartadmin.xml clean package -DskipTests -B`、`mvn -f pom-smartadmin-boot2.xml clean package -DskipTests -B`；pom 已配置 `maven-resources-plugin` 的 `@` 分隔符，`@profiles.active@` 会按 Maven profile 替换，默认 dev，无需命令行再传 `--spring.profiles.active`。
- 非 root 启动时加 `--project.log-directory=/tmp/smartadmin-logs`（IP2Region 需要向日志目录复制 ip2region.xdb）；三个前端都在仓内：管理端 JS（40103）、管理端 TS（40104）、uni-app（H5 40105）；开发环境 `.env.*` 直接请求 `http://127.0.0.1:12300`。
- SQL 种子员工口令哈希沿用上游演示值，首次部署请重置；`t_config.super_password` 万能密码已由上游默认值改为占位 `admin123456`，前后端默认加解密 key 已同步改为 16 位占位值。

## 前端

```bash
pnpm install
pnpm -C tpl-vue3-admin-smartadmin-js dev
pnpm -C tpl-vue3-admin-smartadmin-ts dev
pnpm -C tpl-vue3-uniapp-smartadmin dev:h5
```

三个前端分别使用独立端口：JS 管理端 40103、TS 管理端 40104、uni-app H5 40105；接口地址由各端 `.env.development` / `.env.localhost` / `.env.test` 的 `VITE_APP_API_URL` 配置（默认 `http://127.0.0.1:12300`，走 CORS 直连）。

## 安全约定

仓库里只有占位值。口令统一 `admin123456`，地址统一 `127.0.0.1` / `localhost`。SQL 种子账号使用上游演示 Argon2id 哈希，首次部署请重置；真实口令放本机 `env/*.env`（已 gitignore）。提交前跑：

```bash
node scripts/audit.mjs .
```

## 来源

源仓 `service-java/ruoyi-boom`；本仓由 `.agents/skills/tpl-repo` 导出，重新同步仍走该技能，不手工改目录名。

本仓基于 [1024-lab/smart-admin](https://github.com/1024-lab/smart-admin) 3.0.0（MIT License，Copyright (c) 2020 1024-lab）拆分导出；SmartAdmin 源码头部的版权声明、根 LICENSE 与出处须保留。
