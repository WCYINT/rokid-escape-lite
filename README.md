# 逃离家人 · 眼镜版（Rokid AIUI / Ink）

把原来的 3D 网页游戏**简化**成适配 Rokid 眼镜的版本：单色显示、大字号、单屏操作、纯逻辑状态机。

## 为什么不是直接搬 3D

Rokid 眼镜通过 **AIUI（Ink 页面框架 + 单色波导显示）** 运行应用，不支持桌面浏览器那套 WebGL 全场景渲染；眼镜视野窄、只显示单色文字与简单图形，交互以触控/语音为主。
所以这里保留游戏**玩法内核**（潜行、五把锁、躲藏、地下室），把表现层换成眼镜能跑的形态：

| 原版（3D） | 眼镜版 |
|---|---|
| 第一人称自由移动 | 房间之间跳转 |
| 3D 追逐 + 视线判定 | 危险度（搜索/移动 +1，满 3 被抓） |
| 躲柜子避开视线 | 躲藏把危险度清零 |
| 五把彩色锁 + 钥匙 | 五把钥匙散落五个房间 |
| 地下室开车逃走 | 地下室拿最后一把钥匙 |

## 目录

```
rokid-escape/
├── app.json                 # 应用配置（页面、窗口样式）
├── package.json
├── pages/index/index.ink    # AIUI 页面：UI + 游戏逻辑（Vue 风格 SFC）
├── game/core.js             # 与 UI 无关的纯逻辑（浏览器预览与单测共用）
└── index.html               # 浏览器预览版：同一套逻辑，可直接打开验证
```

## 玩法

- 目标：集齐 **5 把钥匙**（白/黑/红/黄/绿），从门厅去院子即逃出
- **搜索**：在当前房间找钥匙，危险度 +1
- **躲起来**：危险度清零（每个房间都有藏身处）
- **移动**：换房间，危险度 +1
- 危险度满 3 → 被抓

关键路线（19 步可通关）：搜 → 躲 → 门厅 → 搜 → 躲 → 厨房 → 搜 → 躲 → 地下室 → 搜 → 躲 → 门厅 → 客厅 → 躲 → 搜 → 躲 → 门厅 → 院子。

## 本地验证

```bash
# 纯逻辑单测（无需依赖）
node -e "const{create}=require('./game/core.js');const g=create();g.search();console.log(g.state.message)"

# 浏览器预览（同一套逻辑，模拟眼镜窄屏）
open index.html
```

## 在 Rokid 上调试

1. `npm create @yodaos-pkg/aiui-agent@latest` 生成空项目，或用本仓库结构直接替换 `pages/`
2. 用 AIUI Studio（https://aiui.rokid.com/）打开项目 → 模拟器预览
3. 真机调试：眼镜与电脑同一局域网 → Studio 选择设备 → 推送
   （参考 `open.rokid.com/aiui/guide/debug/real_device_debug`）

> 说明：`index.ink` 只使用了最基础的 `<page>/<view>/<text>`、`{{}}` 插值、`@tap` 与 `<style>`，没有依赖冷门 API；如果真机上某些属性名不同（例如数据集取值的写法），按 Studio 的报错微调即可。

## 校验结果

- `app.json` 合法 JSON
- `index.ink` 标签闭合（view 11 开 11 闭）、`<script setup>` 内 JS 通过语法检查
- 核心逻辑单测：完美路线 19 步 `win`；连搜不躲 4 步 `lose`；未集齐钥匙出大门被拦下
