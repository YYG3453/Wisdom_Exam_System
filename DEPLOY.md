# 智慧在线考试与能力评估平台 — 部署与联调说明

本项目**不依赖 Docker**：中间件请在操作系统上自行安装或使用已有实例，以下为原生部署要点。

## 1. 版本矩阵（与当前工程一致）

- JDK：**17**
- Spring Boot：**3.5.13**
- Spring Cloud：**2025.0.2**
- Spring Cloud Alibaba：**2025.0.0.0**
- MyBatis-Plus：**3.5.7**（`mybatis-plus-spring-boot3-starter`）
- MySQL：**8.0**
- Redis：**7**（`exam-core` 已引入 `spring-boot-starter-data-redis`）
- RocketMQ：**Broker 5.3.3**（客户端：`rocketmq-v5-client-spring-boot-starter` **2.3.5**）
- Nacos：**2.2.3**（注册与配置；开发期可设 `NACOS_ENABLED=false`，网关走静态 `http://127.0.0.1:端口`）
- ElasticSearch：**8.6**（题库检索扩展位）

## 2. 数据库初始化（MySQL）

1. 安装并启动 **MySQL 8.0**，确保可从本机访问（默认 `127.0.0.1:3306`）。
2. 使用 root 或具备建库权限的账号，执行仓库内脚本：  
   `sql/exam_platform.sql`  
   （脚本会创建库 `dev_exam_platform` 并写入初始角色与管理员。）
3. 若库名、账号与默认不一致，请设置环境变量或修改 `user-service` 的 `application.yml`：  
   `MYSQL_HOST`、`MYSQL_PORT`、`MYSQL_DB`、`MYSQL_USER`、`MYSQL_PASSWORD`。  
   当前项目默认：`MYSQL_USER=root`、`MYSQL_PASSWORD=123456`。
4. 默认管理员：**`admin` / `admin123`**（BCrypt 存储）。

客户端示例（命令行）：

```bash
mysql -h127.0.0.1 -P3306 -uroot -p < sql/exam_platform.sql
```

## 3. 其他中间件（按需安装，均为原生进程）

以下仅为最小联调建议，端口与 `application.yml` 中默认值保持一致即可。

### Redis 7

- 安装官方 Redis for Windows（或 WSL/Linux 下 `redis-server`），监听 **6379**。
- `exam-core` 使用：`REDIS_HOST`、`REDIS_PORT`、`REDIS_PASSWORD`（可选）。

### Nacos 2.2.3

- 从 Nacos 发行页下载 **2.2.3**，解压后执行单机模式（官方文档：`startup.sh -m standalone` / Windows 下对应脚本或 `cmd` 启动）。
- 默认控制台端口 **8848**。若启用服务发现，将各服务 `NACOS_ENABLED` 设为 `true` 并配置 `NACOS_ADDR`。

### ElasticSearch 8.6

- 下载 **8.6.x** 压缩包，解压后按官方说明启动（单机可关闭安全插件仅用于开发，生产请按规范开启安全与 TLS）。
- 默认 HTTP **9200**。在 `question-service` 等模块中配置 ES 地址后再接检索代码。

### RocketMQ 5.3.3

- 使用 Apache RocketMQ **5.3.3** 二进制包，分别启动 **NameServer** 与 **Broker**（5.x 若使用 Proxy，按官方文档配置）。
- 在 `exam-core`、`message-service` 的 `application.yml` 中填写与发行版一致的地址（如 NameServer `127.0.0.1:9876` 或 5.x 文档要求的项）。未启动 RocketMQ 时，请勿在对应服务中开启会强依赖 Broker 的生产者/消费者逻辑，或临时移除相关 Starter 以免启动失败。

## 4. 后端启动顺序（本地直连，无需 Nacos）

1. `user-service`（8083）  
2. `system-auth`（8081，通过 `USER_SERVICE_URL` 或 `exam.services.user-base-url` 指向 user-service）  
3. `exam-gateway`（8000）  
4. 其余微服务可按需启动（均已提供 `/v1/health`，网关已配置静态 URI 路由）。

编译打包：

```bash
mvn -DskipTests package
```

## 5. 前端

```bash
cd exam-frontend
npm install
npm run dev
```

- 开发代理：`/api` → `http://127.0.0.1:8000`（网关）。  
- 登录：`POST /api/auth/login`，请求体 `{ "username":"admin","password":"admin123" }`。  
- 注册：`POST /api/auth/register`，请求体 `{ "username":"...", "password":"...", "realName":"..." }`（注册成功后返回与登录相同的令牌结构）。

生产构建：

```bash
cd exam-frontend
npm run build
```

将 `exam-frontend/dist` 部署到 **Nginx**（或 IIS），并把 `/api` 反向代理到网关地址。

## 6. 自动化测试（登录 / 注册 / HTTP 状态）

在项目根目录执行（需 JDK 17、无需启动 MySQL，使用 H2 内存库）：

```bash
mvn -pl exam-common,user-service,system-auth test
```

覆盖要点（`user-service` 集成测试 + `system-auth` 校验测试）：

- 登录成功 **HTTP 200**、`code=200`；密码错误 **HTTP 401**、`code=401`
- 注册成功、重复用户名 **HTTP 409**；参数非法 **HTTP 400**
- 演示接口：`/v1/demo/business/{code}` 对齐 **402、403、502、503**；`/v1/demo/server-error` → **500**
- 受保护接口：`/v1/secure/me` 无 Token → **401**；学生 Token 访问 `/v1/secure/admin/ping` → **403**；带有效 Token 的 `/v1/secure/me` → **200** 且返回 JSON 数据
- `system-auth`：`POST /refresh` 空 body → **HTTP 400**

网关与浏览器侧错误提示：前端 `exam-frontend/src/api/http.ts` 已对 **400、401、402、403、404、500、502、503** 做文案映射；网关下游不可达时常见 **502**（以实际 Spring Cloud Gateway 版本为准）。

可选：服务已启动时，在 PowerShell 中执行 `.\scripts\Verify-GatewayErrors.ps1` 做快速探测。

## 7. 常见问题

- **网关 404**：确认目标微服务已启动，且网关 `application.yml` 中 `URI_*` 与本地端口一致。  
- **登录失败**：确认 MySQL 已导入脚本且 `user-service` 能连上库；确认 `system-auth` 能访问 `user-service` 的 URL。  
- **Nacos 未启用**：保持 `NACOS_ENABLED=false`，网关使用各服务本机 HTTP 地址即可联调。  
- **Redis / RocketMQ / ES 未装**：仅启动不依赖这些组件的服务即可；`exam-core` 在连接 Redis 失败时可能影响启动，需先起 Redis 或暂时调整该服务的 Redis 自动配置策略。
