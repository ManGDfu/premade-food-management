# 预制菜供应链管理系统

数据库课程设计项目。系统覆盖采购、仓储、生产、销售和权限管理，使用 React、FastAPI 和 SQL Server，以 18 张业务数据表为基础。

## 双击打开网页

下载仓库 ZIP 并解压，双击根目录的 [index.html](./index.html)。网页会直接进入演示仪表盘，无需联网、安装依赖或启动数据库。可以浏览各业务模块、筛选数据、查看订单明细和工单用料需求。演示使用虚构样例数据，录入与订单状态操作在下方完整项目中体验。

## 运行完整项目

**环境要求**：Python 3.14，Node.js 22.13+ 或 24，SQL Server（可用 Express），以及 ODBC Driver 18 for SQL Server。

1. 用 SSMS 连接 SQL Server，新建空数据库 `PreMadeFoodDB`。选中这个数据库后，依次执行 [01-schema.sql](./database/01-schema.sql) 和 [02-demo-data.sql](./database/02-demo-data.sql)。示例数据包括本地测试账号与业务单据。
2. 在仓库根目录打开 PowerShell，安装依赖并启动后端。连接配置示例使用 Windows 身份验证，默认实例为 `localhost\SQLEXPRESS`。实例名或数据库名不同时，调整复制出的 `backend/.env`。

   ```powershell
   Copy-Item backend/.env.example backend/.env
   python -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt
   Set-Location backend
   ..\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
   ```

3. 从仓库根目录另开一个终端，启动前端。

   ```powershell
   Set-Location frontend
   npm ci
   npm run dev -- --host localhost --port 5173 --strictPort
   ```

4. 访问 [本地系统](http://localhost:5173) 并使用 `user0001` / `Pass@123` 登录。其余测试角色与 API 见 [系统设计](./docs/system-design.md)。后端提供 [Swagger 文档](http://127.0.0.1:8000/docs) 和 [数据库连通检查](http://127.0.0.1:8000/api/health/db)。

完整系统沿用课程实验的明文密码和用户 ID 验证，仅供本地实验。公开演示使用根目录的静态网页。

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| `index.html` | 可离线打开的独立演示网页 |
| `frontend/` | React、TypeScript、Ant Design 和 Vite 前端 |
| `backend/` | FastAPI 接口、服务与 SQLAlchemy 模型 |
| `database/` | 建表脚本和虚构测试数据 |
| `docs/` | 业务说明、API 速查、数据库结构与 E-R 图 |

- [数据库结构与 E-R 图](./docs/database-schema.md)
- [系统设计与 API 速查](./docs/system-design.md)

## 更新和发布演示网页

修改前端后，在 `frontend/` 中运行 `npm ci` 和 `npm run build:demo`，即可更新仓库根目录的 `index.html` 与第三方声明。

上传时将解压得到的仓库目录**里面的文件和子目录**放到 GitHub 仓库根目录。如需在线展示，打开仓库 **Settings → Pages**，选择 **Deploy from a branch**，发布源设为 `main` 分支和 `/ (root)`。访问 Pages 地址即可体验同一套样例界面。

## 许可证

项目源码采用 [MIT License](./LICENSE)。离线网页所含依赖的声明见 [THIRD-PARTY-NOTICES.md](./THIRD-PARTY-NOTICES.md)。
