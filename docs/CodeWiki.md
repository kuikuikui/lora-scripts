# SD-Trainer (LoRA-scripts) Code Wiki

## 1. 项目概述

SD-Trainer（也称为LoRA-scripts）是一个为 [kohya-ss/sd-scripts](https://github.com/kohya-ss/sd-scripts.git) 提供的训练GUI、脚本预设和一键训练环境。它旨在简化Stable Diffusion模型的训练过程，特别是LoRA和Dreambooth训练。

### 主要功能
- 提供直观的WebUI界面，用于配置和启动训练任务
- 支持多种训练类型：SD LoRA、SDXL LoRA、SD Dreambooth、SDXL 微调、SD3 LoRA、Flux LoRA等
- 集成TensorBoard用于训练监控
- 集成WD 1.4 Tagger用于自动生成训练数据标签
- 提供标签编辑器用于手动调整标签
- 支持模型提取、合并等工具脚本

## 2. 目录结构

```
├── assets/              # 静态资源文件
├── config/              # 配置文件目录
│   ├── presets/         # 预设配置文件
│   ├── autosave/        # 自动保存的配置文件
│   └── default.toml     # 默认配置
├── huggingface/         # Hugging Face相关配置
├── logs/                # 训练日志目录
├── mikazuki/            # 核心应用代码
│   ├── app/             # Web应用相关代码
│   ├── hook/            # 钩子脚本
│   ├── schema/          # 前端模式定义
│   ├── scripts/         # 辅助脚本
│   ├── tagger/          # 标签生成器
│   └── utils/           # 工具函数
├── output/              # 训练输出目录
├── scripts/             # 训练脚本目录
│   ├── dev/             # 开发版脚本（支持SD3、Flux等新模型）
│   └── stable/          # 稳定版脚本（支持SD、SDXL）
├── sd-models/           # 模型存放目录
├── gui.py               # 应用入口文件
├── install.bash         # Linux安装脚本
├── install.ps1          # Windows安装脚本
├── run_gui.sh           # Linux启动脚本
└── run_gui.ps1          # Windows启动脚本
```

### 核心目录详解

#### mikazuki/ 目录
- **app/**: 包含FastAPI应用、API路由、配置管理等
- **schema/**: 前端配置模式定义，用于WebUI表单生成
- **tagger/**: 包含WD 1.4 Tagger实现，用于自动生成图像标签
- **utils/**: 工具函数，如设备检测、训练辅助等

#### scripts/ 目录
- **dev/**: 开发版脚本，支持最新模型如SD3、Flux
- **stable/**: 稳定版脚本，支持SD和SDXL模型
- **各子目录**: 包含训练网络、Dreambooth、ControlNet等不同类型的训练脚本

## 3. 系统架构

### 整体架构

SD-Trainer采用前后端分离的架构：

1. **后端**: 基于FastAPI的Python服务，提供API接口和训练任务管理
2. **前端**: 基于Web的用户界面，通过API与后端交互
3. **训练引擎**: 基于kohya-ss/sd-scripts的训练脚本
4. **辅助服务**: TensorBoard和标签编辑器

### 核心流程

1. **用户通过WebUI配置训练参数**
2. **前端将配置发送到后端API**
3. **后端生成训练配置文件（.toml）**
4. **后端启动训练任务**
5. **训练过程中，TensorBoard实时监控**
6. **训练完成后，模型保存到output目录**

### 模块关系图

```
+------------------+     +------------------+     +------------------+
|    Web UI        |     |    FastAPI       |     |    训练脚本       |
|    (前端)         | <-> |    (后端API)      | <-> |    (kohya-ss)     |
+------------------+     +------------------+     +------------------+
         ^                        |                        ^
         |                        v                        |
         |                +------------------+            |
         |                |    任务管理       |            |
         |                |    (tasks.py)     |            |
         |                +------------------+            |
         |                        |                        |
         v                        v                        v
+------------------+     +------------------+     +------------------+
|  标签编辑器       |     |    配置管理       |     |    模型管理       |
|  (tageditor)     |     |    (config.py)    |     |    (output/)      |
+------------------+     +------------------+     +------------------+
                              ^
                              |
                      +------------------+
                      |    设备检测       |
                      |    (devices.py)   |
                      +------------------+
```

## 4. 核心模块

### 4.1 应用入口 (gui.py)

应用的主入口点，负责：
- 解析命令行参数
- 准备运行环境
- 启动TensorBoard（可选）
- 启动标签编辑器（可选）
- 启动FastAPI服务器

**关键函数**:
- `launch()`: 启动整个应用
- `run_tensorboard()`: 启动TensorBoard服务
- `run_tag_editor()`: 启动标签编辑器服务

### 4.2 应用服务 (mikazuki/app/)

#### application.py

FastAPI应用的核心配置，负责：
- 初始化FastAPI应用
- 配置CORS中间件
- 挂载静态文件
- 注册API路由
- 应用启动和关闭处理

**关键组件**:
- `app`: FastAPI应用实例
- `app_startup()`: 应用启动时执行的初始化函数
- `lifespan()`: 应用生命周期管理

#### api.py

提供RESTful API接口，负责：
- 处理训练任务请求
- 管理训练脚本执行
- 提供标签生成功能
- 处理文件选择和浏览
- 管理训练任务状态

**关键API端点**:
- `/run`: 启动训练任务
- `/run_script`: 运行辅助脚本
- `/interrogate`: 执行标签生成
- `/tasks`: 获取任务状态
- `/graphic_cards`: 列出可用GPU

### 4.3 任务管理 (mikazuki/tasks.py)

负责管理训练任务的生命周期，包括：
- 任务创建和跟踪
- 任务状态管理
- 任务终止

### 4.4 标签生成器 (mikazuki/tagger/)

基于WD 1.4 Tagger，用于自动生成图像标签，支持：
- 多种模型选择
- 批量处理
- 阈值调整
- 标签过滤和排序

### 4.5 训练脚本 (scripts/)

基于kohya-ss/sd-scripts，提供多种训练类型：
- **LoRA训练**: 针对不同模型的LoRA训练脚本
- **Dreambooth训练**: 基于Dreambooth方法的微调
- **ControlNet训练**: 训练ControlNet模型
- **Textual Inversion**: 训练文本反转嵌入

## 5. 关键类与函数

### 5.1 应用核心

#### `launch()` (gui.py)

**功能**: 启动整个SD-Trainer应用

**参数**:
- 无直接参数，使用全局`args`变量获取命令行参数

**返回值**:
- 无返回值，启动服务器后持续运行

**流程**:
1. 准备运行环境
2. 检查端口可用性
3. 启动TensorBoard和标签编辑器
4. 启动FastAPI服务器

#### `app_startup()` (application.py)

**功能**: 应用启动时的初始化函数

**参数**:
- 无参数

**返回值**:
- 无返回值

**流程**:
1. 加载应用配置
2. 加载前端模式定义
3. 加载预设配置
4. 检查Torch GPU可用性
5. 在Windows上自动打开浏览器

### 5.2 API接口

#### `create_toml_file()` (api.py)

**功能**: 处理训练任务请求，生成配置文件并启动训练

**参数**:
- `request`: FastAPI请求对象，包含训练配置

**返回值**:
- `APIResponse`: 包含训练任务信息的响应

**流程**:
1. 解析请求数据
2. 验证训练数据和模型
3. 处理提示词配置
4. 生成TOML配置文件
5. 启动训练任务

#### `run_interrogate()` (api.py)

**功能**: 执行图像标签生成

**参数**:
- `req`: TaggerInterrogateRequest对象，包含标签生成配置
- `background_tasks`: FastAPI后台任务对象

**返回值**:
- `APIResponseSuccess`: 表示任务已启动的成功响应

**流程**:
1. 选择标签生成模型
2. 在后台启动标签生成任务

### 5.3 工具函数

#### `check_torch_gpu()` (mikazuki/utils/devices.py)

**功能**: 检查Torch GPU可用性

**参数**:
- 无参数

**返回值**:
- 无返回值，结果存储在全局变量中

#### `validate_data_dir()` (mikazuki/utils/train_utils.py)

**功能**: 验证训练数据目录是否有效

**参数**:
- `data_dir`: 训练数据目录路径

**返回值**:
- `bool`: 目录是否有效

#### `validate_model()` (mikazuki/utils/train_utils.py)

**功能**: 验证模型路径是否有效

**参数**:
- `model_path`: 模型路径
- `model_type`: 模型类型

**返回值**:
- `Tuple[bool, str]`: (是否有效, 错误信息)

## 6. 依赖关系

### 核心依赖

| 依赖项 | 用途 | 来源 |
|-------|------|------|
| Python 3.10 | 运行环境 | 系统 |
| Git | 版本控制和子模块管理 | 系统 |
| FastAPI | 后端API框架 | requirements.txt |
| Uvicorn | ASGI服务器 | requirements.txt |
| Torch | 深度学习框架 | 自动安装 |
| Diffusers | 扩散模型库 | 自动安装 |
| kohya-ss/sd-scripts | 训练脚本 | 子模块 |
| TensorBoard | 训练监控 | 自动安装 |
| Gradio | 标签编辑器UI | 自动安装 |

### 安装流程

1. **克隆仓库**:
   ```bash
   git clone --recurse-submodules https://github.com/Akegarasu/lora-scripts
   ```

2. **安装依赖**:
   - Windows: 运行 `install.ps1`
   - Linux: 运行 `install.bash`
   - 中国大陆: 运行 `install-cn.ps1` (Windows) 或修改脚本使用国内源

## 7. 运行方式

### WebUI模式

1. **启动应用**:
   - Windows: 运行 `run_gui.ps1`
   - Linux: 运行 `run_gui.sh`

2. **访问界面**:
   - 默认地址: http://127.0.0.1:28000
   - 可通过命令行参数修改主机和端口

### 命令行参数

| 参数 | 类型 | 默认值 | 描述 |
|------|------|-------|------|
| `--host` | str | "127.0.0.1" | 服务器主机名 |
| `--port` | int | 28000 | 服务器端口 |
| `--listen` | bool | false | 启用监听模式 |
| `--skip-prepare-environment` | bool | false | 跳过环境准备步骤 |
| `--disable-tensorboard` | bool | false | 禁用TensorBoard |
| `--disable-tageditor` | bool | false | 禁用标签编辑器 |
| `--tensorboard-host` | str | "127.0.0.1" | TensorBoard主机 |
| `--tensorboard-port` | int | 6006 | TensorBoard端口 |
| `--localization` | str | | 界面本地化设置 |
| `--dev` | bool | false | 开发者模式 |

### 传统脚本模式

1. **激活虚拟环境**:
   ```bash
   source venv/bin/activate  # Linux
   ```

2. **编辑训练脚本**:
   - Windows: 编辑 `train.ps1`
   - Linux: 编辑 `train.sh`

3. **运行训练**:
   - Windows: 运行 `train.ps1`
   - Linux: 运行 `train.sh`

## 8. 配置说明

### 配置文件结构

SD-Trainer使用TOML格式的配置文件，主要配置文件包括：

1. **default.toml**: 默认配置
2. **presets/**: 预设配置目录，包含不同训练类型的推荐配置
3. **autosave/**: 自动保存的配置文件，按时间戳命名

### 主要配置项

| 配置项 | 描述 | 示例值 |
|-------|------|-------|
| `train_data_dir` | 训练数据目录 | "./train/my_dataset" |
| `pretrained_model_name_or_path` | 预训练模型路径 | "./sd-models/v1-5-pruned.safetensors" |
| `output_dir` | 输出目录 | "./output" |
| `resolution` | 训练分辨率 | "512,512" |
| `train_batch_size` | 训练批次大小 | 2 |
| `learning_rate` | 学习率 | 1e-4 |
| `max_train_epochs` | 最大训练轮数 | 10 |
| `save_every_n_epochs` | 每N轮保存一次 | 1 |
| `network_dim` | LoRA网络维度 | 32 |
| `network_alpha` | LoRA网络Alpha值 | 16 |

## 9. 扩展与定制

### 添加新的训练类型

1. **在 `trainer_mapping` 中添加新的训练类型** (api.py):
   ```python
   trainer_mapping = {
       # 现有映射
       "new-trainer": "./scripts/path/to/new_trainer.py",
   }
   ```

2. **在 `mikazuki/schema/` 中添加对应的前端配置模式**:
   创建新的 `.ts` 文件，定义前端表单字段

3. **更新前端代码** (如果需要):
   前端会自动加载新的模式定义

### 自定义训练脚本

1. **在 `scripts/` 目录中添加新脚本**
2. **在 `avaliable_scripts` 中注册脚本** (api.py):
   ```python
   avaliable_scripts = [
       # 现有脚本
       "path/to/your_script.py",
   ]
   ```

## 10. 故障排除

### 常见问题

1. **端口被占用**
   - 症状: 启动时提示端口已被使用
   - 解决: 使用 `--port` 参数指定其他端口

2. **CUDA内存不足**
   - 症状: 训练时出现CUDA out of memory错误
   - 解决: 减小 `train_batch_size` 或 `resolution`

3. **训练数据无效**
   - 症状: 启动训练时提示"训练数据集路径不存在或没有图片"
   - 解决: 检查 `train_data_dir` 路径是否正确，确保目录中包含图片文件

4. **模型路径无效**
   - 症状: 启动训练时提示模型路径无效
   - 解决: 检查 `pretrained_model_name_or_path` 路径是否正确，确保模型文件存在

### 日志与调试

- **训练日志**: 存储在 `logs/` 目录中
- **TensorBoard**: 可通过 http://localhost:6006/ 访问训练监控
- **控制台输出**: 包含启动和运行时的详细信息

## 11. 总结

SD-Trainer (LoRA-scripts) 是一个功能强大的Stable Diffusion训练工具，通过提供直观的WebUI界面和丰富的训练选项，大大简化了模型训练过程。它支持多种训练类型，包括LoRA、Dreambooth、ControlNet等，适用于不同的训练需求。

该项目的架构清晰，模块划分合理，通过前后端分离的设计，提供了良好的用户体验和扩展性。无论是初学者还是经验丰富的开发者，都可以通过SD-Trainer快速上手模型训练，定制自己的Stable Diffusion模型。

### 未来发展方向

- 支持更多新模型和训练方法
- 增强WebUI功能，提供更直观的参数调整界面
- 优化训练性能，支持更多硬件加速选项
- 提供更多预设配置，简化不同场景的训练设置

## 12. 参考资料

- [kohya-ss/sd-scripts](https://github.com/kohya-ss/sd-scripts.git) - 核心训练脚本
- [Stable Diffusion](https://stability.ai/stable-diffusion) - 基础模型
- [LoRA: Low-Rank Adaptation of Large Language Models](https://arxiv.org/abs/2106.09685) - LoRA技术论文
- [DreamBooth: Fine Tuning Text-to-Image Diffusion Models for Subject-Driven Generation](https://arxiv.org/abs/2208.12242) - Dreambooth技术论文
