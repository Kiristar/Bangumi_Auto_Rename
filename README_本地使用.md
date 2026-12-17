# Bangumi Auto Rename — macOS 本地操作手册

本仓库已配置好 **Python 3.12 虚拟环境**，用于批量整理动画目录为 Emby 可刮削结构，并**保留原文件名中的压制组 / 压制信息**。

上游项目：[KimigaiiWuyi/Bangumi_Auto_Rename](https://github.com/KimigaiiWuyi/Bangumi_Auto_Rename)（分支 `web`）

---

## 一、环境说明（已完成可跳过）

| 项目 | 路径 / 命令 |
|------|-------------|
| Python | `/opt/homebrew/bin/python3.12`（勿用系统默认 3.14） |
| 虚拟环境 | 项目内 `.venv/` |
| 依赖安装 | 使用 `requirements_docker.txt`（不含 Windows 专用 `pywin32`） |
| Web 端口 | `5999` |

### 若需从零重建虚拟环境

```bash
cd "/Users/shuyu/Downloads/工具/Bangumi_Auto_Rename"

# 如未安装 Python 3.12
brew install python@3.12

rm -rf .venv
/opt/homebrew/bin/python3.12 -m venv .venv
source .venv/bin/activate
pip install -U pip
pip install -r requirements_docker.txt
```

> **不要**直接 `pip install -r requirements.txt`：其中含 `pywin32`，在 macOS 上会失败。

---

## 二、启动

```bash
cd "/Users/shuyu/Downloads/工具/Bangumi_Auto_Rename"
./run.sh
```

或手动：

```bash
cd "/Users/shuyu/Downloads/工具/Bangumi_Auto_Rename"
source .venv/bin/activate
python -m src.start
```

浏览器打开：**http://127.0.0.1:5999**

停止：在运行该命令的终端按 `Ctrl + C`。

---

## 三、首次配置（右上角「配置」）

### 必填

1. **TMDB API 密钥**  
   申请：https://www.themoviedb.org/settings/api  
   复制「API 密钥」（API Key），不是 Read Access Token。

2. **整理输出路径**（按你的库结构填写）  
   - **动漫路径**：TV 动画整理后的目标目录  
   - **动漫电影路径**：剧场版 / OVA 等电影类目标目录  
   - 如需同时整理真人剧 / 电影，再填电视剧路径、电影路径  

3. **重命名模式**（强烈建议）  
   - **链接**（默认）：硬链接；源文件不动，失败时会尝试软链接  
   - **复制**：占双倍空间，最安全  
   - **剪切**：会移动源文件，**慎用**；勿与 AI 模式同时用于正式库  

### 可选：AI 识别

- 适合 BD 分集与 TMDB 不一致、结构很乱的情况  
- 需配置 OpenAI 兼容 API 或 Gemini  
- 仍建议先用「链接」模式小范围测试  
- README 原文提醒：**不要在移动（剪切）模式下启用 AI**

### Docker 挂载路径

本机非 Docker 使用可忽略；Linux Docker 场景才需要。

---

## 四、日常批量整理流程

1. 启动程序 → 打开 http://127.0.0.1:5999  
2. 确认配置里输出路径、模式正确  
3. 点击 **添加任务**，选择要整理的**源目录**（某部动画或合集文件夹）  
4. 确认类型为 **动漫**（或按实际勾选）  
5. 预览 / 确认映射无误后执行  
6. 到目标目录检查命名与目录结构  
7. 在 Emby 中刷新媒体库  

### 建议习惯

- **先用一部动画试跑**，确认刮削与命名满意后再大批量  
- 默认用 **硬链接**：目标目录删错了，源文件一般还在  
- 源目录与目标目录尽量在**同一磁盘卷**（硬链接才能生效；跨卷会退回软链接）

---

## 五、输出命名与目录（保留压制信息）

### 目录结构（示意）

```text
动漫路径/
└── 番名 (年份)/
    ├── Season1/
    │   ├── S01E01 - [字幕组] 原文件名 [1080p].mkv
    │   └── S01E02 - [字幕组] 原文件名 [1080p].mkv
    ├── Season2/
    └── Season0/          # 特典等
```

### 文件名格式

```text
S01E01 - [VCB-Studio] Some Anime - 01 [Ma10p_1080p].mkv
└─┬──┘   └──────────────── 原文件名（含压制组 / 编码信息）────────┘
  Emby 刮削认这段
```

- 前缀 `SxxExx` 供 Emby / TMDB 匹配  
- 后面保留原始文件名，**压制组、分辨率、编码信息不丢**  
- 传统规则与 AI 模式均按此方式命名（本地已对齐）

---

## 六、qBittorrent 下载完成自动整理（可选）

在 qBittorrent：**工具 → 设置 → 下载 → Torrent 完成时运行**，填入例如：

```bash
curl --data-urlencode "path=%F" --data-urlencode "tag=%G" "http://127.0.0.1:5999/sendTask" -f
```

- `%F`：种子实际下载路径（必用）  
- `%G`：标签；动漫建议带 `anime`，电影带 `movie`；不处理可用 `no_process`  
- 需保证本工具已在后台运行（`./run.sh`）

---

## 七、更新上游代码

```bash
cd "/Users/shuyu/Downloads/工具/Bangumi_Auto_Rename"
git pull origin web

# 依赖若有变更，再装一次
source .venv/bin/activate
pip install -r requirements_docker.txt
```

更新后若 AI 命名又变回仅 `S01E01.mkv`，检查 `src/rename/ai_processor.py` 是否仍保留  
`SxxExx - 原文件名` 的修改。

---

## 八、常见问题

| 问题 | 处理 |
|------|------|
| 打不开网页 | 确认已 `./run.sh`，访问 http://127.0.0.1:5999 |
| TMDB 搜不到 / 报错 | 检查 API Key、网络（可能需代理） |
| 硬链接失败 | 源与目标是否同卷；可改用「复制」 |
| 识别错季 / 错集 | 日志调 DEBUG；复杂系列（如物語）不建议用本工具 |
| 刮削错了想回退 | 「链接」模式下直接删目标侧文件即可，一般不影响源 |
| `pip install` 失败提到 pywin32 | 改用 `requirements_docker.txt` |

日志等级可在配置页改为 `DEBUG`，便于提 Issue 或自查。

---

## 九、常用命令速查

```bash
# 进入项目
cd "/Users/shuyu/Downloads/工具/Bangumi_Auto_Rename"

# 启动
./run.sh

# 激活虚拟环境（调试 / 重装依赖时）
source .venv/bin/activate

# 更新代码
git pull origin web
```

配置文件位置（运行后生成）：项目下 `config.json` / `data/`（已在 `.gitignore` 中，不会提交）。
