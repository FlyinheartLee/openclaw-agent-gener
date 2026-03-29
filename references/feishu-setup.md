# 飞书应用创建指南

创建飞书机器人应用，用于与新 Agent 绑定。

---

## 步骤1: 登录飞书开放平台

1. 访问 https://open.feishu.cn/
2. 使用企业账号登录（或个人账号）
3. 进入"开发者后台"

---

## 步骤2: 创建企业自建应用

1. 点击"创建企业自建应用"
2. 填写应用信息：
   - **应用名称**: 建议与 Agent 名称一致（如 "销售助手"）
   - **应用描述**: 简要说明用途
   - **应用图标**: 可选，上传一个图标
3. 点击"确定创建"

---

## 步骤3: 获取凭证信息

创建成功后，自动进入应用详情页：

### 在"凭证与基础信息"页面：

复制以下信息（后面需要提供给 Agent Gener）：

```
App ID: cli_xxxxxxxxxxxxxxxx
App Secret: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

**注意**: App Secret 只在首次显示时可见，请务必保存！

---

## 步骤4: 配置机器人能力

1. 左侧菜单点击"机器人"
2. 开启"机器人"开关
3. 配置机器人信息：
   - **显示名称**: 用户在飞书中看到的名称
   - **描述**: 机器人功能描述
   - **头像**: 机器人头像

---

## 步骤5: 配置权限

1. 左侧菜单点击"权限管理"
2. 搜索并添加以下权限：

**必需权限**:
- `im:chat:readonly` - 获取群组信息
- `im:message:send` - 发送消息
- `im:message.group_msg` - 接收群消息
- `im:message.p2p_msg` - 接收私聊消息

**推荐权限**:
- `contact:user.department:readonly` - 获取用户部门信息
- `contact:user.employee_id:readonly` - 获取用户 employee ID

3. 点击"批量开通"

---

## 步骤6: 配置事件订阅（重要）

1. 左侧菜单点击"事件订阅"
2. 开启"事件订阅"开关
3. 配置"请求地址":
   ```
   https://your-openclaw-domain/webhook/feishu
   ```
   或本地测试：
   ```
   https://your-ngrok-url/webhook/feishu
   ```

4. 在"加密策略"中：
   - **Encrypt Key**: 点击"更新"生成，复制此密钥
   - **Verification Token**: 可选，用于验证请求来源

5. 添加订阅事件：
   - `im.message.receive_v1` - 接收消息事件
   - `im.chat.member.user.added_v1` - 用户入群事件（可选）

---

## 步骤7: 发布应用

1. 左侧菜单点击"版本管理与发布"
2. 点击"创建版本"
3. 填写版本信息：
   - **版本号**: 如 1.0.0
   - **更新说明**: 如 "初始版本"
4. 点击"申请发布"
5. 等待管理员审批（如果是企业账号）

---

## 步骤8: 使用机器人

发布成功后：

1. 在飞书移动端或桌面端
2. 搜索应用名称
3. 添加机器人为好友 或 将机器人添加到群组
4. 开始对话！

---

## 常见问题

### Q1: 无法收到消息？

检查清单：
- ✅ 事件订阅地址配置正确且可访问
- ✅ 订阅了 `im.message.receive_v1` 事件
- ✅ 已开启机器人能力
- ✅ 用户已添加机器人好友或在同一群组

### Q2: 提示"权限不足"？

确保已开通：
- `im:message:send` 发送消息权限
- `im:message.group_msg` 接收群消息权限

### Q3: 本地测试如何配置？

使用 ngrok 暴露本地服务：
```bash
ngrok http 18789
```
然后将 https URL 配置到飞书事件订阅。

### Q4: 一个飞书应用可以绑定多个 Agent 吗？

不可以。每个飞书应用对应一个 Agent。
需要多个 Agent 时，创建多个飞书应用。

---

## 提供给 Agent Gener 的信息

创建完成后，准备好以下信息：

```
App ID: cli_xxxxx
App Secret: xxxxx
Encrypt Key: xxxxx（事件订阅页面获取）
```

然后告诉主 Agent：
> "帮我创建一个飞书机器人，App ID 是 cli_xxxxx..."
