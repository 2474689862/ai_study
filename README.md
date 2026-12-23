# AI 学习助手（AI Study Assistant）

基于 **JavaEE 8 + Struts 2.5 + Tomcat 9 + MySQL 8** 的错题管理与 AI 学习助手。目标是把“错题本”从静态记录工具变成能识别、能讲解、能跟踪薄弱点的学习闭环。

> 定位：个人学习项目 / 课程设计演示，不是生产级系统。请勿存放真实的付费 API Key 或他人隐私数据。

---

## 一、功能概览

| 能力 | 说明 |
|---|---|
| 错题拍照识别 | 图片预处理（EXIF 纠正、分辨率归一化、长图切带）→ 视觉链路转写（本机 Ollama 视觉 / 云端视觉 API / 本地 OCR）→ 文字模型结构化 JSON |
| 本地 OCR 兜底 | 视觉链路选「本地 OCR」时使用内置 RapidOCR（PP-OCRv4），只提取题目文字并快速填写题干与题型，不保证公式精度 |
| 公式显示 | 服务端输出 LaTeX，前端用本地 KaTeX（离线 vendor）渲染，无 CDN 依赖 |
| 题型覆盖 | 11 种模板：选择 / 判断 / 填空 / 简答 / 解答 / 阅读 / 实验 / 写作 / 听力 / 翻译 / 计算 |
| 学科覆盖 | 高中九门学科，预置 66 个分类（首次启动自动灌入） |
| AI 服务可切换 | 本地 Ollama / 云端 API / 自动 / 纯本地规则，设置页保存后立即生效，无需重启 Tomcat |
| 配置热生效 | 优先级：环境变量 > 设置页（`t_setting` 表）> `ai.properties` > 代码默认值 |
| API Key 保护 | Key 以 AES-GCM 加密后入库（`enc:v1:` 前缀），界面只回显后四位 |
| 识别可信度校验 | 识别后可选联网检索核对（默认免 Key 档 / AnySearch 档），命中结果作为证据回注 |
| AI 对话带个人数据 | 问答时注入当前用户的错题统计、学科分布、薄弱题型 |
| 部署零手工 | 启动时自动建库、建表、灌种子数据、创建演示账号 |

主要页面：登录/注册（JSP + EL）、首页概览、上传识别、错题本、学习总结、AI 助手、多轮对话、分类管理、设置、个人中心。

---

## 二、技术栈

- **JDK 11**（`maven.compiler.release=11`；联网检索使用 `java.net.http.HttpClient`）
- **Apache Tomcat 9.x**（JavaEE 8 / `javax.servlet` 4.0，不能使用 Tomcat 10/11）
- **Struts 2.5.33**（`javax.servlet` 体系，Struts 6/7 已切换到 Jakarta）
- **MySQL 8**（`utf8mb4`，JDBC 直连，无连接池）
- **Jackson 2.17.2**、**Log4j2 2.20.0**
- 前端：登录页 `index.jsp`（JSP + EL 服务端渲染），其余页面为原生 HTML/CSS/JS，无前端框架与构建步骤
- AI：本机 Ollama（`qwen3` / `qwen2.5vl`）或 OpenAI 兼容云端接口（主要适配 DeepSeek）
- 本地 OCR：RapidOCR 0.0.7（PP-OCRv4 + ONNX Runtime，只打包 PP-OCRv4 所需模型）

---

## 三、快速开始

### 0. 准备

需要 JDK 11、Maven 3.8+、MySQL 8（本地已启动）、Tomcat 9.x。

### 1. 配置数据库

复制模板并按本机情况修改（`db.properties` 已被 git 忽略，可放心写密码）：

```bash
# Windows
copy src\main\resources\db.properties.example src\main\resources\db.properties
# macOS / Linux
cp src/main/resources/db.properties.example src/main/resources/db.properties
```

也可以不改文件，改用环境变量覆盖（优先级更高）：

```bash
DB_URL=jdbc:mysql://127.0.0.1:3306/ai_study?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true&useSSL=false&allowMultiQueries=true
DB_USER=root
DB_PASSWORD=你的密码
```

> 应用启动时会执行 `CREATE DATABASE IF NOT EXISTS ai_study`，数据库账号需要有建库权限；权限不足时先手动建库：
> `CREATE DATABASE ai_study DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;`
> 表结构与种子数据在首次启动时自动创建，无需手工执行 SQL。

### 2. 打包

```bash
mvn clean package -DskipTests
```

产物：`target/ai-study.war`（约 34 MB，已剔除未使用的 PP-OCRv3 模型）。

### 3. 部署

**方式 A：手动部署到 Tomcat**

```bash
cp target/ai-study.war <TOMCAT_HOME>/webapps/
<TOMCAT_HOME>/bin/startup.sh      # Windows: startup.bat
```

等待日志出现 `[AI-Study] 数据库初始化完成` 后访问 `http://localhost:8080/ai-study/`。

**方式 B：IDEA**

1. `Run → Edit Configurations → + → Tomcat Server → Local`，选择本机 Tomcat 9；
2. `Deployment` 添加 `Artifact: ai-study:war exploded`，Application context 填 `/ai-study`；
3. 确认 HTTP 端口未被占用（如 8080 被占用可改 8088）；
4. 启动后访问 `http://localhost:8088/ai-study/`。

### 4. 登录账号

| 账号 | 密码 | 角色 |
|---|---|---|
| `student` | `123456` | 学习者（演示数据） |
| `admin` | `admin123` | 管理员 |

---

## 四、AI 服务配置

进入网站「设置 → AI 服务」，支持四种模式：

| 模式 | 说明 | 需要什么 |
|---|---|---|
| `ollama` | 全部走本机 Ollama | 本机装好 Ollama 并拉取模型 |
| `cloud` | 文字任务走云端 API | 云端 Base URL + API Key |
| `auto` | 有云端 Key 用云端，否则探测 Ollama，再否则纯本地规则 | 视配置而定 |
| `local` | 只用本地规则模板，不调用任何模型 | 无 |

本机 Ollama 提供两种方案（设置页点选后保存生效）：

| 方案 | 模型 | 磁盘 | 适用 |
|---|---|---|---|
| 完整（默认） | 文字 `qwen3:8b` + 识图 `qwen2.5vl:7b` | 约 11 GB | 显存 ≥ 8 GB，文字质量更好 |
| 轻量 | 文字与识图都用 `qwen2.5vl:7b` | 约 6 GB | 显存较小，只拉一个模型 |

文字链路与视觉链路分开配置：设置页「视觉链路」可独立选择本机 Ollama 视觉、云端视觉 API、本地 OCR 或关闭识图；未配置或关闭时识图会给出明确提示，不自动继承文字链路的云端 Key 与模型。

云端 API 主要适配 DeepSeek（`https://api.deepseek.com/v1`，模型 `deepseek-flash` / `deepseek-v4-pro`，老账号可用 `deepseek-chat`）。厂商适配分级：DeepSeek、自定义兼容网关为完整适配；OpenAI、Moonshot、智谱、通义兼容、硅基流动为可选但受限；Anthropic、Gemini、Azure、百炼未适配。

---

## 五、目录结构

```
src/main/java/com/aistudy/
  action/      Struts Action（Auth / Question / Upload / Ai / Settings / Profile / Catalog）
  ai/          AiConfig、AiService、LocalAdvisor、QuestionVerifier、RapidOcrEngine
  config/      AppSettings —— t_setting 内存覆盖层（热生效）
  dao/         JDBC DAO（User / Catalog / Question / Upload / Summary / Ai / Setting）
  listener/    AppInitListener —— 启动建库建表灌种子
  model/       实体与 PageResult
  search/      联网检索（默认档 / AnySearch 档 / 缓存）
  util/        DbUtil / PasswordUtil / CryptoUtil / JsonUtil / UploadPaths / ImagePreprocessor / LatexNormalizer
  web/         SecurityHeadersFilter / HealthServlet / UploadServlet

src/main/resources/
  ai.properties          AI 服务默认配置（可被设置页覆盖）
  db.properties.example  数据库配置模板（复制为 db.properties 使用）
  db/schema.sql          建表脚本（启动时自动执行）
  db/seed.sql            学科分类与题型种子
  struts.xml             路由表
  log4j2.xml             日志配置

src/main/webapp/
  index.jsp              登录页（JSP 渲染，上下文路径用 EL 输出）
  home.html / questions.html / upload.html / categories.html / ai.html
  summary.html / chat.html / settings.html / profile.html
  css/app.css            全站样式（蓝色主题）
  js/                    api.js / qtype.js / latex.js / ai-health.js / settings.js
  vendor/katex/          本地 KaTeX，离线可用
  error/404.jsp, 500.jsp 统一错误页
  WEB-INF/web.xml        Struts 过滤器、安全头过滤器、UploadServlet、HealthServlet
```

图片存放在 Web 应用之外，默认 `${user.home}/ai-study-uploads`，可用环境变量 `APP_UPLOADS_DIR` 或 JVM 参数 `-Dapp.uploads.dir` 修改；`/uploads/*` 由 `UploadServlet` 代理读取。

---

## 六、项目文档

| 文档 | 内容 |
|---|---|
| [需求规格说明书](docs/需求规格说明书.docx) | 系统边界、角色权限、功能需求与验收标准、异常流程、非功能需求 |
| [架构与数据库设计说明书](docs/架构与数据库设计说明书.docx) | 分层与模块、核心链路、技术选型依据（ADR）、E-R 与表结构、安全与性能设计 |
| [接口清单](docs/接口清单.docx) | 全部 `.action` 接口、`/health`、`/uploads/*` 的参数、返回与错误码 |
| [测试报告](docs/测试报告.docx) | 构建验证、启动冒烟、静态检查、未覆盖路径与风险 |
| [AI_LOG](docs/AI_LOG.docx) | AI 工具使用范围、逐阶段留痕、未采纳建议与学术诚信说明 |

---

## 七、安全说明

- `src/main/resources/db.properties` 已被 git 忽略，请只在本机使用；提交前确认 `git status` 中没有它。
- `mvn package` 会把本机 `db.properties` 打进 `target/ai-study.war`，该 war 只适合自己部署，不要分发给他人。
- API Key 使用 AES-GCM 加密入库，密钥由 `APP_SECRET` 派生；未设置时使用代码内演示密钥，真实使用请设置足够长的 `APP_SECRET`。
- 当前所有登录用户都可修改全局设置（含 AI 服务），这是课程演示的简化取舍，不要部署到公网供多用户使用。
- 已实现：密码 SHA-256(salt + 明文) 存储、PreparedStatement 防注入、会话鉴权、统一错误页、基础安全响应头（`X-Content-Type-Options` / `X-Frame-Options` / `Referrer-Policy`）。
- 已知不足：无 CSRF Token、无角色级权限控制、无自动化单元测试。
