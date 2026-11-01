---
title: 用户手册
description: 账号注册、充值、API Key 创建与常用客户端配置
sidebar: false
---

# 用户手册

欢迎使用 GeekAPI。本手册介绍账号注册、充值、API Key 创建以及常用客户端的配置方式。

**一句话说明：** 先在本站注册账号并充值（新用户目前有免费额度），再创建自己的 API Key。支持服务商配置的客户端可以直接填写本站信息；Codex CLI 等命令行和开发工具可以通过 CC Switch 统一管理配置。

## 一、准备工作

### 使用前先认识的概念

| 名称          | 作用                                                                                                    |
| ------------- | ------------------------------------------------------------------------------------------------------- |
| CC Switch     | 配置管理工具，不是聊天客户端。用于统一管理 API 服务商，并把配置应用到 Codex CLI、Codex Desktop 等工具。 |
| API Key       | 客户端访问本站的密码。泄露后别人可能消耗你的余额。                                                      |

你不需要把上游服务商的 Key 填到 CC Switch。客户端只使用你在本站生成的 API Key。

### 安装并配置 CC Switch

本手册中的 Codex CLI、Codex Desktop 使用 CC Switch 保存、切换并应用 GeekAPI 配置。MiniMax Code、Kimi Code、WorkBuddy AI、Qoder、TRAE、Xiaomi MiMo、DeepSeek Harness 和 ZCode 则直接在应用内配置，无需先安装 CC Switch。

<CCSwitchDownloads />

如果下载卡片未能显示，请前往 [CC Switch 官方 Release](https://github.com/farion1231/cc-switch/releases/latest) 获取最新稳定版。

双击dmg文件，拖拽安装即可

![image.png](../assets/image-9.png)

```bash
# macOS 用户推荐使用 Homebrew 安装
brew install --cask cc-switch

# 更新
brew upgrade --cask cc-switch
```

#### 导入 GeekAPI 配置

安装完成后，打开 CC Switch，新建或导入 GeekAPI 配置，并选择需要使用该配置的客户端或命令行工具。

![image.png](../assets/image-1.png)

![image.png](../assets/image-14.png)

![image.png](../assets/image-2.png)

能够正常显示账户余额，说明 GeekAPI 配置已经生效。

### 推荐安装的 Skills（可选）

以下工具不是使用 GeekAPI 的必需项。如果你使用支持 Skills 的 AI 编程助手，可按需安装：

| Skill | 适用场景 | 项目地址 |
| --- | --- | --- |
| Ponytail | 约束编程助手采用最小完整改动，减少无关代码和过度设计。 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| Lark CLI Skills | 让编程助手操作飞书/Lark 的消息、文档、日历、任务等能力。 | [larksuite/cli](https://github.com/larksuite/cli) |
| cua-driver | 让编程助手操作桌面应用和浏览器，完成点击、输入、窗口切换等界面自动化任务。 | [trycua/cua](https://github.com/trycua/cua/tree/main/libs/cua-driver) |
| frontend-design | 为网页、组件和应用界面提供设计指导，改善布局、配色、排版与交互效果。 | [anthropics/skills](https://github.com/anthropics/skills/tree/main/skills/frontend-design) |

## 二、账户与余额

### 注册账号

（支持邮箱或Github账号登录）

![image.png](../assets/image-12.png)

![image.png](../assets/image-23.png)

![image.png](../assets/image-6.png)

1. 打开本站首页：[https://geekapi.cc/](https://geekapi.cc/)。

2. 点击“注册”按钮，勾选我已阅读并同意[服务条款](https://geekapi.cc/legal/terms)、[使用政策](https://geekapi.cc/legal/usage-policy)、[服务特定条款](https://geekapi.cc/legal/service-specific-terms)

3. 填写邮箱、用户名和密码。若页面要求邮箱验证码，请先完成验证。

4. 提交注册。

5. 注册成功后，使用刚才的账号登录。

如果提示邮箱已存在，不要重复注册，直接点击“登录”或“忘记密码”。如果收不到验证码，请检查垃圾邮件，并确认邮箱地址没有输入错误。

### 登录后先做什么

登录后，先进入“个人中心”“控制台”或类似页面。通常可以看到余额、使用量、API Key、模型列表和充值入口。

**安全提醒：** 不要把登录密码和 API Key 发给任何人。客服或管理员一般不需要你提供完整 Key。截图、发日志或寻求帮助时，请只保留前几位，其余内容打码。

### 充值余额

![image.png](../assets/image-4.png)

![image.png](../assets/image-13.png)

1. 进入“充值/订阅”页面。

2. 选择充值或订阅充值金额。

3. 确认订单金额、到账余额和支付方式。

4. 完成支付后回到控制台，刷新页面查看余额。

余额通常会按照模型价格和实际用量扣除。不同模型的单价可能不同，长文本、图片、联网或大上下文请求也可能消耗更多余额。使用前请先查看站点的“价格”“模型计费”或“公告”页面。

**当前定价以OpenAI 官方保持一致为1:1，后续如有变动调整，以公告等通知为准；**

官方模型定价参考文档：https://developers.openai.com/api/docs/models

支付成功但余额没有变化时，先等待几分钟并刷新页面；仍未到账，请保留订单号和支付时间，联系客服，不要重复支付。

### 创建 API Key

![image.png](../assets/image-24.png)

![image.png](../assets/image-20.png)

1. 进入“API 密钥”页面。

2. 点击“创建密钥”按钮。

3. 填写名称、分组。

4. 设置额度、有效期或权限，按自己的需要填写。

5. 创建成功后，立即复制并保存 Key。很多站点只在创建时完整显示一次。

推荐为不同设备或不同用途创建不同 Key。某一台设备丢失或 Key 泄露时，只需要禁用这一枚，不会影响其他设备。

页面提供“模型权限”“分组”“额度限制”，请确保该 Key 有权访问你准备使用的模型。

### 查看可用模型

在本站的“模型列表”“模型广场”或 API 文档页面查看准确的模型 ID。模型 ID 必须完全一致，不能只填写模型的中文名称或宣传名称。

| 需要记录的内容      | 示例写法             | 注意事项                                   |
| ------------------- | -------------------- | ------------------------------------------ |
| API 地址 / Base URL | `https://geekapi.cc` | 以站点 API 文档为准，是否带 `/v1` 不要猜。 |
| API Key             | `sk-xxxxxxxx`        | 这是本站生成的 Key，不是上游 Key。         |
| 模型 ID             | `站点展示的模型ID`   | 复制站点列出的完整 ID。                    |

```bash
export GEEK_API_KEY="sk-请替换为实际值"

# 请求并格式化输出
curl --fail-with-body -sS 'https://geekapi.cc/v1/models' \
  -H "Authorization: Bearer ${GEEK_API_KEY}" \
  | jq .
```

## 三、客户端/CLI使用指南

CC Switch 是配置管理工具；实际对话在客户端中完成。请按下面对应的客户端章节操作，不同应用的服务商配置不会自动互相同步。

### 桌面客户端接入速查

以下八款均为桌面应用。下文以 macOS 界面说明接入步骤，其他系统或版本的菜单位置可能不同。

按“首页 → 设置 → API 与模型 → 保存 → 会话选用”完成配置。红框标出关键操作位置，具体说明见各步骤正文，**点击截图可查看大图**。

| 桌面客户端 | 参考版本 | 接入入口 | API 地址 |
| --- | --- | --- | --- |
| [MiniMax Code](#minimax-code) | 3.1.2 | 设置 → 用量与模型 → 自定义模型 | `https://geekapi.cc` |
| [Kimi Code](#kimi-code) | 1.1.0 | 设置 → 模型供应商 | `https://geekapi.cc` |
| [WorkBuddy AI](#workbuddy-ai) | 5.8.4 | 设置 → 模型 → 添加模型 | `https://geekapi.cc` |
| [Qoder](#qoder) | 0.4.8 | 设置 → 模型 → 添加模型 | `https://geekapi.cc` |
| [TRAE](#trae) | 3.6.4 | 设置 → 模型 → 添加模型 → 自定义模型 | `https://geekapi.cc` |
| [Xiaomi MiMo / MiMo Code](#mimo-code) | 26.1014.140704 | 设置 → 模型 → 添加供应商 | `https://geekapi.cc` |
| [DeepSeek Harness](#deepseek-harness) | 0.2.0-rc.2 | 设置 → 模型 → 添加模型提供商 → 自定义模型 API | `https://geekapi.cc` |
| [ZCode](#zcode) | 3.16.3 | 设置 → 模型设置 → 添加供应商 → 创建自定义供应商 | `https://geekapi.cc` |

以上客户端的基础地址统一填写 `https://geekapi.cc`，无需附加 `/v1`、`/responses` 或 `/chat/completions`。直接调用 HTTP 接口时，标准接口路径见[接口文档的接入信息](/reference/#接入信息)。

开始前准备好本站 API Key，以及该 Key 可用的**文本模型 ID**。桌面应用的品牌不限制你必须使用同名模型，也不表示本站一定提供该品牌的模型。API Key 的分组和权限决定实际可用模型，查询方式见[查看可用模型](#查看可用模型)。

::: tip 模型参数按实际能力填写
截图中的模型 ID 和能力参数仅供示例。模型 ID 必须来自你的可用模型列表；上下文、最大输出 Token、推理等级和附件类型应按所选模型的实际能力填写，不清楚的可选项先保留默认值。
:::

配置后，在新会话中明确选中 GeekAPI 下的模型，先发送下面这条指令：

```text
只回复“连接成功”，不要读取文件、运行命令或调用其他工具。
```

收到正常回复后，到本站“使用记录”核对请求时间和模型。仅看到“获取模型成功”或“测试连接成功”，还需要完成这一步，才能确认实际会话使用了本站配置。连接测试和对话可能产生少量用量。

### Cherry Studio

#### 配置 GeekAPI

![image.png](../assets/image-25.png)

![image.png](../assets/image-5.png)

支持生图模型

![2fddfba8195e17f9e452c0abcb6c0bb4.png](../assets/2fddfba8195e17f9e452c0abcb6c0bb4.png)

1. 打开 Cherry Studio，进入“设置”或“模型服务商”。

2. 点击新增服务商，选择“OpenAI”或“OpenAI 兼容”类型；如果站点文档指定了其他类型，以站点文档为准。

3. 在 API 地址或 Base URL 中填写：https://geekapi.cc。

4. 在 API Key 中粘贴刚才创建的本站 Key。

5. 添加模型，并填写本站模型列表中的准确模型 ID。

6. 保存配置，选择这个模型，新建会话并发送“你好，请回复连接成功”。

### Cursor

下载插件Roo Code

![image.png](../assets/image-19.png)

![image.png](../assets/image-15.png)

![image.png](../assets/image-10.png)

![image.png](../assets/image-11.png)

![image.png](../assets/image-22.png)

![image.png](../assets/image-7.png)

如果没有配置BaseURL的地方需要Open in Editor

![image.png](../assets/image-17.png)

![image.png](../assets/image-21.png)

成功，可以正常使用了

### VS Code

安装插件Cline

![image.png](../assets/image.png)

![image.png](../assets/image-16.png)

配置文件参考

![e456c7ad64e205935a57704df1f65dd2.png](../assets/e456c7ad64e205935a57704df1f65dd2.png)

![image.png](../assets/image-18.png)

### MiniMax Code {#minimax-code}

本节介绍 **MiniMax Code 桌面应用**的自定义模型接入。

**第 1 步：从首页进入设置**

点击左下角账号，在展开的菜单中点击 **设置**。

[![MiniMax Code：第 1 步，从首页账号菜单进入设置](../public/desktop-clients/minimax-01-home.webp)](/desktop-clients/minimax-01-home.webp)

**第 2 步：打开自定义模型**

在设置侧栏选择 **用量与模型**，切换到 **自定义模型**，点击 **添加模型**。

[![MiniMax Code：第 2 步，用量与模型、自定义模型和添加模型入口](../public/desktop-clients/minimax-02-models.webp)](/desktop-clients/minimax-02-models.webp)

**第 3 步：选择自定义提供商**

展开“提供商”下拉菜单，滚动到列表底部，选择 **其他**，随后填写提供商名称 `GeekAPI`。

[![MiniMax Code：第 3 步，提供商列表底部选择其他](../public/desktop-clients/minimax-03-provider-type.webp)](/desktop-clients/minimax-03-provider-type.webp)

**第 4 步：填写 API、添加模型并保存**

把 API 格式改为 **OpenAI Responses**，接口地址填写 `https://geekapi.cc`，API Key 填写本站 Key。普通接入无需添加自定义 Headers。

点击 **自动获取**读取模型，或点击模型区域的 **添加**手动填写模型 ID。按实际能力设置上下文窗口、最大输出 Token、推理等级和支持的附件，检查后点击 **保存**。

[![MiniMax Code：第 4 步，配置 Responses、根地址、密钥和模型后保存](../public/desktop-clients/minimax-04-api.webp)](/desktop-clients/minimax-04-api.webp)

**第 5 步：返回首页选用模型**

保存后确认模型处于启用状态，可在模型列表点击 **测试模型连通性**。点击 **返回应用**，新建任务，在图中标注的模型入口展开菜单，选择 GeekAPI 下的模型，再发送本章前面的测试指令。

[![MiniMax Code：第 5 步，新建任务及输入框旁的模型选择入口](../public/desktop-clients/minimax-05-select-model.webp)](/desktop-clients/minimax-05-select-model.webp)

**注意：** “M Plan”和自定义模型是不同的模型来源。添加 GeekAPI 后仍要在会话中选择对应模型。若只看到 API Key、看不到接口地址，检查提供商是否选成了预设厂商，应选择“其他”。

### Kimi Code {#kimi-code}

本节介绍 **Kimi Code Desktop** 的模型供应商配置。安装入口见 [Kimi Code 桌面版官方快速开始](https://www.kimi.com/code/docs/kimi-code-desktop/getting-started.html)。

**第 1 步：从首页打开设置**

点击首页左下角的齿轮 **设置**。

[![Kimi Code：第 1 步，首页左下角的设置入口](../public/desktop-clients/kimi-01-home.webp)](/desktop-clients/kimi-01-home.webp)

**第 2 步：添加模型供应商**

在设置侧栏点击 **模型供应商**，再点击 **添加供应商**。如果已经添加 GeekAPI，可直接点击对应行编辑。

[![Kimi Code：第 2 步，模型供应商与添加供应商入口](../public/desktop-clients/kimi-02-providers.webp)](/desktop-clients/kimi-02-providers.webp)

**第 3 步：填写 API 与模型并保存**

名称填写 `GeekAPI`，**API 协议**选择 `OpenAI`，API Key 填写本站 Key，**Base URL**填写 `https://geekapi.cc`。

点击 **获取模型列表**，或点击 **添加模型**手动填写。每行的“模型 ID”和“上下文”是必填项，“显示名”可选；上下文填写所选模型支持的 Token 数。核对后点击 **保存**。

[![Kimi Code：第 3 步，OpenAI 协议、Base URL、模型列表及保存按钮](../public/desktop-clients/kimi-03-api.webp)](/desktop-clients/kimi-03-api.webp)

**第 4 步：在新会话选用模型**

关闭设置，创建新会话并选择工作区。点击输入框旁的模型菜单，在 **GeekAPI** 分组中选中模型，再发送测试指令。

[![Kimi Code：第 4 步，首页模型菜单中的 GeekAPI 分组](../public/desktop-clients/kimi-04-select-model.webp)](/desktop-clients/kimi-04-select-model.webp)

**注意：** “Kimi 订阅”是内置供应商，自定义 GeekAPI 应添加在“自定义供应商”区域。客户端登录状态或 Kimi 会员状态不能代替本站 API Key；模型显示名也不能代替模型 ID。

### WorkBuddy AI {#workbuddy-ai}

本节介绍 **WorkBuddy AI** 桌面版的自定义模型配置，下载入口：[WorkBuddy AI](https://www.workbuddy.ai/)。

**第 1 步：从首页进入设置**

点击左下角账号，再点击菜单中的 **设置**。本版本会打开独立的设置窗口。

[![WorkBuddy AI：第 1 步，首页账号菜单和设置入口](../public/desktop-clients/workbuddy-01-home.webp)](/desktop-clients/workbuddy-01-home.webp)

**第 2 步：添加自定义模型**

在设置窗口左侧选择 **模型**，点击“自定义模型”区域的 **添加模型**。

[![WorkBuddy AI：第 2 步，独立设置窗口中的模型页](../public/desktop-clients/workbuddy-02-models.webp)](/desktop-clients/workbuddy-02-models.webp)

**第 3 步：填写 API、测试并保存**

供应商选择 **自定义**，**接口地址**填写 `https://geekapi.cc`，API Key 填写本站 Key，**模型名称**填写本站返回的模型 ID。

在“高级配置”中按实际能力选择工具调用、图片输入和思考模式等选项；普通 OpenAI 兼容接入无需开启“自定义协议”。点击 **测试连接**，检查结果后点击 **保存**。

[![WorkBuddy AI：第 3 步，自定义供应商、接口地址、模型 ID、测试连接和保存](../public/desktop-clients/workbuddy-03-api.webp)](/desktop-clients/workbuddy-03-api.webp)

**第 4 步：返回主窗口选用模型**

关闭设置窗口，新建任务，展开输入框右下方的模型菜单，在 **自定义模型** 分组中选中刚配置的模型，再发送测试指令。

[![WorkBuddy AI：第 4 步，首页模型菜单中的自定义模型](../public/desktop-clients/workbuddy-04-select-model.webp)](/desktop-clients/workbuddy-04-select-model.webp)

**注意：** 表单写的是“模型名称”，这里实际需要模型参数值，例如本站返回的 `gpt-6-astra`，不能填写 `GeekAPI` 或自取的中文名称。如果界面明确要求完整接口地址，请按该版本提示和[接口文档](/reference/#文本生成-chat-completions)核对。

### Qoder {#qoder}

以下步骤适用于 **Qoder 桌面版 0.4.8**，下载入口：[Qoder](https://qoder.com/)。

**第 1 步：从首页进入设置**

点击左下角用户菜单，选择 **设置**。

[![Qoder：第 1 步，首页用户菜单中的设置](../public/desktop-clients/qoder-01-home.webp)](/desktop-clients/qoder-01-home.webp)

**第 2 步：打开模型管理**

在设置侧栏选择 **模型**，点击右上角的 **添加模型**。

[![Qoder：第 2 步，模型设置和添加模型按钮](../public/desktop-clients/qoder-02-models.webp)](/desktop-clients/qoder-02-models.webp)

**第 3 步：选择兼容供应商**

展开供应商下拉菜单，在底部“自定义”分组选择 **OpenAI Compatible**。

[![Qoder：第 3 步，自定义分组中的 OpenAI Compatible](../public/desktop-clients/qoder-03-provider-type.webp)](/desktop-clients/qoder-03-provider-type.webp)

**第 4 步：填写协议、API 和模型 ID**

**API 类型**选择 **Responses API**，**接口地址（Base URL）** 填写 `https://geekapi.cc`。填写本站 API Key 和准确的 **Model ID**；如需多个模型，可点击 **添加 Model ID**。核对后点击 **下一步**。

[![Qoder：第 4 步，Responses API、Base URL、API Key 和 Model ID](../public/desktop-clients/qoder-04-api.webp)](/desktop-clients/qoder-04-api.webp)

**第 5 步：配置模型能力并校验保存**

核对显示名称、支持的上下文窗口和默认上下文窗口，按模型能力选择“视觉”和“思考模式”。界面默认的 `200K` 不代表模型的服务端上限。填写完整后点击 **校验并添加模型**。

[![Qoder：第 5 步，模型能力及校验并添加模型按钮](../public/desktop-clients/qoder-05-capabilities.webp)](/desktop-clients/qoder-05-capabilities.webp)

校验成功后返回任务页面，在模型菜单中选择新增模型，再发送测试指令。

**注意：** 若所选模型仅支持 Chat Completions，应在第 4 步改选 **Chat Completions API**；不要选择会固定官方地址的厂商预设。

### TRAE {#trae}

本节对应 **TRAE 桌面版 3.6.4** 的 Agent 界面，官方入口：[TRAE](https://www.trae.ai/)。

**第 1 步：从首页打开设置**

点击左下角账号，选择 **设置**。

[![TRAE：第 1 步，首页账号菜单和设置入口](../public/desktop-clients/trae-01-home.webp)](/desktop-clients/trae-01-home.webp)

**第 2 步：进入模型管理**

在设置侧栏选择 **模型**，点击 **添加模型**。

[![TRAE：第 2 步，模型页与添加模型按钮](../public/desktop-clients/trae-02-models.webp)](/desktop-clients/trae-02-models.webp)

**第 3 步：选择自定义模型**

展开供应商列表，选择顶部的 **自定义模型**。

[![TRAE：第 3 步，供应商列表中的自定义模型](../public/desktop-clients/trae-03-provider-type.webp)](/desktop-clients/trae-03-provider-type.webp)

**第 4 步：填写 API 并添加模型**

**API 格式**选择 **OpenAI Responses API**，保持 **完整 URL**开关关闭。**自定义请求地址**填写 `https://geekapi.cc`，不要以 `/` 结尾；界面会自动补上 `/responses`。

填写本站返回的 **模型 ID**，“模型展示名称”可写成 `GeekAPI / 模型ID`，**API 密钥**填写本站 Key。按需检查“高级配置”，点击 **添加模型**完成校验和保存；界面提示连通性测试会产生少量 Token 用量。

[![TRAE：第 4 步，Responses 协议、地址、模型 ID、密钥和添加模型按钮](../public/desktop-clients/trae-04-api.webp)](/desktop-clients/trae-04-api.webp)

**地址示例：**

```text
API 格式：OpenAI Responses API
完整 URL：关闭
填写地址：https://geekapi.cc
最终请求：https://geekapi.cc/responses
```

如果选择 **OpenAI Chat Completions 格式**，同样填写 `https://geekapi.cc`，应用自动追加 `/chat/completions`。不要在关闭“完整 URL”的情况下填写完整端点，否则可能重复拼接路径。

**第 5 步：在新任务中选用模型**

返回应用，打开输入框旁的模型菜单，在 **自定义模型** 分组中选择 GeekAPI 模型，再发送测试指令。模型在菜单中的名称由“模型展示名称”决定。

[![TRAE：第 5 步，首页模型菜单中的 GeekAPI 模型](../public/desktop-clients/trae-05-select-model.webp)](/desktop-clients/trae-05-select-model.webp)

### Xiaomi MiMo / MiMo Code {#mimo-code}

桌面应用名称为 **Xiaomi MiMo**，下载入口：[Xiaomi MiMo 桌面客户端](https://mimo.xiaomimimo.com/desktop/)。以下介绍自定义模型的配置步骤。

**第 1 步：从首页进入设置**

点击左下角账号，在菜单中选择 **设置**。

[![Xiaomi MiMo：第 1 步，首页账号菜单中的设置](../public/desktop-clients/mimo-01-home.webp)](/desktop-clients/mimo-01-home.webp)

**第 2 步：添加供应商并填写 API**

在设置侧栏选择 **模型**，点击 **添加供应商**。供应商 ID 可填写 `geekapi`，名称可填写 `GeekAPI`。**接口地址**填写 `https://geekapi.cc`，**接口协议**选择 **/responses (OpenAI格式)**，API Key 填写本站 Key。

[![Xiaomi MiMo：第 2 步，添加供应商、根地址、Responses 协议与密钥](../public/desktop-clients/mimo-02-providers.webp)](/desktop-clients/mimo-02-providers.webp)

**第 3 步：添加或编辑模型**

向下滚动到“模型列表”，点击 **添加模型**；已有模型可点击右侧编辑按钮。填写模型 ID、展示名、上下文和输出上限，按实际能力选择输入类型，先点击弹窗中的 **保存**。

[![Xiaomi MiMo：第 3 步，模型 ID、展示名、能力参数和模型保存按钮](../public/desktop-clients/mimo-03-model.webp)](/desktop-clients/mimo-03-model.webp)

**第 4 步：检查连接并保存供应商**

点击 **测试连接**，检查状态和返回的模型数量；核对模型列表后，再点击供应商区域底部的 **保存**。返回的模型数量取决于 API Key 的权限。

[![Xiaomi MiMo：第 4 步，测试连接、模型列表和供应商保存按钮](../public/desktop-clients/mimo-04-save.webp)](/desktop-clients/mimo-04-save.webp)

**第 5 步：在会话中选用模型**

关闭设置，打开输入框旁的模型菜单，在 **geekapi** 分组中选择模型，再发送测试指令。

[![Xiaomi MiMo：第 5 步，首页模型菜单中的 geekapi 分组](../public/desktop-clients/mimo-05-select-model.webp)](/desktop-clients/mimo-05-select-model.webp)

**注意：** 若对话仍提示“未开通会员或会员已到期”，先核对当前是否选中了官方内置模型，再切换到自定义 GeekAPI 模型；客户端会员与本站余额分别管理。

### DeepSeek Harness {#deepseek-harness}

以下步骤适用于 **DeepSeek Harness 0.2.0-rc.2** 桌面版。

**第 1 步：从首页进入设置**

点击左下角账号菜单，选择 **设置**。

[![DeepSeek Harness：第 1 步，首页账号菜单中的设置入口](../public/desktop-clients/deepseek-harness-01-home.webp)](/desktop-clients/deepseek-harness-01-home.webp)

**第 2 步：添加模型提供商**

在设置侧栏选择 **模型**，点击 **添加模型提供商**。已有配置可以点击对应提供商旁的 **编辑**。

[![DeepSeek Harness：第 2 步，模型设置和添加模型提供商按钮](../public/desktop-clients/deepseek-harness-02-providers.webp)](/desktop-clients/deepseek-harness-02-providers.webp)

**第 3 步：切换到自定义 API**

在添加窗口底部点击 **自定义模型 API**，进入可填写地址的表单。

[![DeepSeek Harness：第 3 步，自定义模型 API 入口](../public/desktop-clients/deepseek-harness-03-provider-type.webp)](/desktop-clients/deepseek-harness-03-provider-type.webp)

**第 4 步：填写 API 与模型目录**

**Provider ID** 填写以小写字母开头、与已有提供商不重复的标识，例如 `geekapi` 或 `geekapi-example`；**显示名称**填写 `GeekAPI`。

**API 地址**填写 `https://geekapi.cc`，**API 协议**选择 **OpenAI Chat Completions**，**API 密钥**填写本站 Key。在 **模型目录**中点击 **获取可用模型**，或点击 **添加模型**手动填写该 Key 可用的模型 ID。显示名称可写成 `GeekAPI / 模型ID`。

[![DeepSeek Harness：第 4 步，Provider ID、地址、协议、密钥与模型目录](../public/desktop-clients/deepseek-harness-04-api.webp)](/desktop-clients/deepseek-harness-04-api.webp)

```text
API 协议：OpenAI Chat Completions
API 地址：https://geekapi.cc
```

“API 地址”填写基础地址，不要附加 `/chat/completions` 等接口路径。协议菜单还提供 **OpenAI Responses** 和 **Anthropic Messages**；应按本站所选模型支持的协议选择，不能仅靠切换协议让模型获得对应能力。

**第 5 步：核对模型能力并保存**

点击模型行右侧的 **模型选项**箭头，展开上下文窗口、最大输出 token 数和输入类型。按实际能力设置，不确定的可选项先保持默认。完成后滚动到表单底部，点击第 4 步图中标注的 **创建提供商**保存。

[![DeepSeek Harness：第 5 步，展开模型选项填写上下文、输出及输入类型](../public/desktop-clients/deepseek-harness-05-capabilities.webp)](/desktop-clients/deepseek-harness-05-capabilities.webp)

输入框中的 `256K`、`32K` 是占位提示，不代表模型上限。本截图以 `gpt-6.1-sol` 为例，输入类型同时勾选 **文本**和**图片**；配置其他模型时按其实际支持的输入类型选择。

**第 6 步：在新会话选用模型**

关闭设置并新建会话，点击输入框旁的当前模型，再进入 **模型** 菜单，搜索并选择 GeekAPI 下的模型。发送本章前面的测试指令，并到本站使用记录核对请求。

[![DeepSeek Harness：第 6 步，在首页模型菜单中搜索 GeekAPI 模型](../public/desktop-clients/deepseek-harness-06-select-model.webp)](/desktop-clients/deepseek-harness-06-select-model.webp)

已有配置可在 **设置 → 模型**中点击提供商旁的 **编辑**，展开 **自定义设置**后修改 API 地址、协议和模型目录。列表显示“API 密钥已配置”时，不要仅因编辑框为空就判断密钥丢失。

### ZCode {#zcode}

以下步骤适用于 **ZCode 3.16.3** 桌面版，官方使用指南：[ZCode 产品文档](https://zcode.z.ai/cn/docs/welcome)。

**第 1 步：从首页进入设置**

点击首页左下角的齿轮 **设置**。

[![ZCode：第 1 步，首页左下角的设置入口](../public/desktop-clients/zcode-01-home.webp)](/desktop-clients/zcode-01-home.webp)

**第 2 步：添加模型供应商**

在设置侧栏选择 **模型设置**，点击右上角 **添加供应商**。

[![ZCode：第 2 步，模型设置与添加供应商按钮](../public/desktop-clients/zcode-02-providers.webp)](/desktop-clients/zcode-02-providers.webp)

**第 3 步：创建自定义供应商**

在“其他”分组中点击 **创建自定义供应商**。已有 GeekAPI 配置时，可直接在左侧“自定义供应商”中选择对应条目。

[![ZCode：第 3 步，其他分组中的创建自定义供应商入口](../public/desktop-clients/zcode-03-provider-type.webp)](/desktop-clients/zcode-03-provider-type.webp)

**第 4 步：填写 API 地址、协议与密钥**

新条目默认名为“新供应商”，可通过详情右上角 **更多 → 重命名**改为 `GeekAPI`。**Base URL**填写 `https://geekapi.cc`，**API 格式**选择 **Responses (/responses)**，**API Key**填写本站 Key，并保持供应商开关开启。

```text
供应商名称：GeekAPI
Base URL：https://geekapi.cc
API 格式：Responses (/responses)
API Key：本站生成的 API Key
```

基础地址无需附加 `/v1` 或 `/responses`。若所选模型使用 Chat Completions 协议，将 **API 格式**改为 **Chat Completions (/chat/completions)**，基础地址仍填写 `https://geekapi.cc`。

[![ZCode：第 4 步，GeekAPI 根地址、Responses 协议、隐藏的密钥与添加模型入口](../public/desktop-clients/zcode-04-api.webp)](/desktop-clients/zcode-04-api.webp)

**第 5 步：添加或编辑模型并保存**

在“模型列表”右侧点击 **添加模型**，填写本站可用的准确 **模型 ID**；已有模型可点击该行的铅笔图标 **编辑模型配置**。

先保留 **智能配置**的默认设置，核对上下文窗口和最大输出 Token。需要调整输入类型、模型能力或推理等级时，展开 **高级配置**，按所选模型实际支持的能力填写，再点击 **保存**。界面中的占位值和勾选项不代表所有模型都支持这些能力。

[![ZCode：第 5 步，模型 ID、智能配置、高级能力与保存按钮](../public/desktop-clients/zcode-05-model.webp)](/desktop-clients/zcode-05-model.webp)

返回列表后，确认供应商和模型的开关均已开启。模型行的 **测试模型**按钮可用于检查连接，测试可能产生少量用量。

**第 6 步：在新任务中选用 GeekAPI 模型**

点击 **返回工作区**并新建任务，打开输入框右下角的模型菜单，再展开菜单顶部的 **供应商**，选择 **GeekAPI**。

[![ZCode：第 6 步，在新任务的模型菜单中选择 GeekAPI 供应商](../public/desktop-clients/zcode-06-select-provider.webp)](/desktop-clients/zcode-06-select-provider.webp)

回到模型菜单，选中 GeekAPI 下的模型，按需调整思考强度。随后发送本章前面的测试指令，并到本站“使用记录”核对请求时间和模型。

[![ZCode：第 6 步，GeekAPI 供应商下的模型与思考强度](../public/desktop-clients/zcode-07-select-model.webp)](/desktop-clients/zcode-07-select-model.webp)

**注意：** 在模型菜单中同时核对供应商和模型 ID。只添加供应商、未添加模型，或关闭了供应商、模型开关，都可能导致会话中无法选用对应模型；Z.ai、Start Plan 等内置套餐与本站 API Key 分别管理。

### Codex CLI

Codex CLI 是 OpenAI 官方推出的终端编程工具，支持 macOS、Linux 和 Windows。请通过以下官方入口了解和下载：

- [Codex CLI 官方文档](https://developers.openai.com/codex/cli)
- [Codex CLI GitHub Releases](https://github.com/openai/codex/releases/latest)

#### 安装 Codex CLI

macOS 或 Linux：

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
```

macOS 也可以使用 Homebrew：

```bash
brew install --cask codex
```

Windows PowerShell：

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"
```

安装完成后检查版本：

```bash
codex --version
```

#### 使用 CC Switch 配置

无需手动编辑 Codex 配置文件或在终端设置 API Key。打开 CC Switch，选择 GeekAPI 配置和 Codex，然后点击“应用”即可。具体操作可参考[安装并配置 CC Switch](#安装并配置-cc-switch)。

应用配置后，如果 Codex CLI 已经打开，请先退出并重新启动。进入需要处理的项目目录后运行：

```bash
cd /path/to/your/project
codex
```

### Codex Desktop

Codex Desktop 是 Codex 的桌面应用形态。可以从以下官方入口下载，也可以通过已经安装的 Codex CLI 启动安装程序：

- [Codex App 官方文档](https://developers.openai.com/codex/app)
- [Codex App 官方下载页](https://chatgpt.com/codex?app-landing-page=true)

```bash
codex app
```

<!-- 截图待补充：Codex Desktop 官方下载或首次启动页面 -->

#### 使用 CC Switch 配置

Codex Desktop 与 Codex CLI 均通过 CC Switch 中的 Codex 配置接入 GeekAPI，无需手动修改配置文件：

1. 如果 Codex Desktop 正在运行，请先完全退出应用。

2. 打开 CC Switch，选择已经创建或导入的 GeekAPI 配置。

3. 选择 Codex，然后点击“应用”。

4. 重新打开 Codex Desktop，添加或打开需要处理的本地项目。

5. 新建任务并发送一条简单指令，确认模型能够正常响应。

<!-- 截图待补充：CC Switch 中选择 GeekAPI 并应用到 Codex -->

<!-- 截图待补充：Codex Desktop 添加项目和新建任务页面 -->

如果切换配置后没有生效，请完全退出 Codex Desktop，在 CC Switch 中重新点击“应用”，然后再次启动应用。具体配置过程可参考[安装并配置 CC Switch](#安装并配置-cc-switch)。

### Grok Build

参考项目参考项目https://github.com/xai-org/grok-build

安装

```Shell
curl -fsSL https://x.ai/cli/install.sh | bash   # macOS / Linux / Git Bash
irm https://x.ai/cli/install.ps1 | iex          # Windows PowerShell
grok --version
```

![Image](../assets/c5fd8e7e-c07b-4ba1-818a-14915950daef.png)

![Image](../assets/ace7cf99-20b8-4561-8454-5c261f90fbd6.png)

![Image](../assets/2db2fb48-68f6-4e08-be7e-e0f72a4fb6b6.png)

## 四、其他功能

### 邀请好友返利

![image.png](../assets/image-8.png)

目前返利20%

复制邀请链接分享给好友，当好友充值时，可以自行将返利额度转入账户余额

## 五、常见问题

| 问题                   | 处理方法                                                                |
| ---------------------- | ----------------------------------------------------------------------- |
| 注册后无法登录         | 确认邮箱、密码和验证码；尝试“忘记密码”；不要重复注册同一个邮箱。        |
| 充值后余额没有增加     | 刷新并等待几分钟；核对订单状态；联系客服时提供订单号，不要重复支付。    |
| 401 / Unauthorized     | 检查 API Key 是否复制完整、有无空格、是否已被禁用；确认填的是本站 Key。 |
| 403 / Forbidden        | 账号、分组或 API Key 没有该模型权限，联系管理员确认权限。               |
| 404 / Not Found        | 检查 Base URL 和 `/v1` 路径；不要把完整接口路径重复拼接。               |
| model not found        | 从本站模型列表复制准确的模型 ID，不要凭记忆输入。                       |
| 余额不足               | 充值，或切换到价格更低的模型；也可以检查是否有请求异常消耗余额。        |
| 请求超时               | 先重试一次；确认网络正常；如果持续发生，联系管理员检查线路或上游状态。  |
| 并发问题               | 默认并发为10，订阅套餐会有更高的 并发数                                 |
| 网站短时间内自动退出   | 开发人员专门配置的安全设置，防止异地登录。你可能ip有变化或者使用VPN     |
| CC Switch 切换后不生效 | 确认点击了“应用”，关闭并重新打开客户端，检查客户端是否读取了正确配置。  |
| 桌面客户端找不到 Base URL | 进入“自定义模型/供应商”；MiniMax 选择“其他”，Qoder 选择“OpenAI Compatible”，TRAE 选择“自定义模型”，DeepSeek Harness 选择“自定义模型 API”（编辑已有配置时展开“自定义设置”），ZCode 选择“创建自定义供应商”。 |
| 模型列表能获取，但对话失败 | 检查会话选中的模型、API 协议、Key 的文本分组权限；获取列表不等于生成或工具调用成功。 |
| 配好 GeekAPI 仍提示官方会员不足 | 在当前会话的模型菜单中切换到自定义供应商下的模型；客户端会员与本站余额是两套账户。 |
| 上下文或思考参数报错 | 按所选模型支持范围设置，不要照抄截图中的 Token 上限、推理等级或附件能力。 |

## 六、安全建议

- 为不同设备创建不同 API Key，并写清备注。

- 不要把 API Key 放进公开代码仓库、截图或群聊。

- 发现 Key 泄露后，马上在本站禁用或删除它，再创建新的 Key。

- 定期查看余额和用量记录，发现异常及时联系管理员。

- 不要把账号借给他人，也不要使用来源不明的共享 Key。

## 七、问题反馈

联系客服时，请提供：账号邮箱或用户名、发生时间、客户端名称、模型 ID、错误码和订单号（如果是充值问题）。请不要提供密码、完整 API Key 或完整隐私聊天内容。

推荐按这个顺序自查：账号是否登录 → 余额是否充足 → API Key 是否有效 → 模型是否有权限 → API 地址是否正确 → 客户端是否应用了最新配置。

---

**快速开始：** 注册 → 登录 → 充值 → 创建 API Key → 查看模型 ID → 配置所选客户端（或通过 CC Switch 应用配置）→ 发送测试消息。

说明：页面名称、支付方式、模型价格和 API 地址请以你的本站实际页面及公告为准。

## 八、联系方式

客服微信: 18220652497

<div class="contact-qrcodes">
  <div class="contact-qrcode">
    <strong>微信群</strong>
    <img
      src="../assets/550e8400-e29b-41d4-a716-446655440000.png"
      alt="微信群二维码"
    />
  </div>
  <div class="contact-qrcode">
    <strong>QQ群：932447741</strong>
    <img
      src="../assets/edffbeebd3f187a597bd541de98f994a.png"
      alt="QQ群二维码"
    />
  </div>
</div>
