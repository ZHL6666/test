# HarmonyOS Breakout Game

这是一个使用鸿蒙 (HarmonyOS) ArkTS 开发的经典打砖块小游戏。

## 项目结构

```
HarmonyBreakoutGame/
├── AppScope/                 # 应用级配置
│   ├── app.json5            # 应用配置文件
│   └── resources/           # 应用级资源
├── entry/                   # 主模块
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets  # 入口 Ability
│   │   │   └── pages/Index.ets                # 主页面（游戏逻辑）
│   │   ├── resources/       # 模块资源
│   │   ├── module.json5     # 模块配置
│   │   └── profile/         # 配置文件
│   └── oh-package.json5     # 模块依赖配置
├── build-profile.json5      # 构建配置
└── oh-package.json5         # 项目依赖配置
```

## 游戏特性

- 🎮 经典打砖块玩法
- 🏆 计分系统
- ❤️ 生命系统（3 条命）
- 🎨 彩色砖块
- 👆 触摸拖动控制挡板
- 🔄 游戏结束后可重新开始

## 游戏玩法

1. **开始游戏**: 点击画布开始游戏
2. **控制挡板**: 左右拖动屏幕来控制挡板移动
3. **游戏规则**: 
   - 用挡板反弹小球，击碎所有砖块
   - 如果小球掉落底部，失去一条生命
   - 击碎砖块获得分数（每个 10 分）
   - 生命耗尽则游戏结束
   - 击碎所有砖块获胜

## 开发环境要求

- DevEco Studio 4.0+
- HarmonyOS SDK 5.0.0+
- API Version 12+

## 运行步骤

1. 使用 DevEco Studio 打开项目
2. 连接 HarmonyOS 设备或启动模拟器
3. 点击运行按钮部署应用

## 技术实现

- 使用 `Canvas` 组件进行游戏渲染
- 使用 `@State` 装饰器管理游戏状态
- 使用 `Gesture` 处理触摸手势
- 碰撞检测：球与墙壁、挡板、砖块的碰撞

## 代码说明

### 主要组件

**Index.ets** - 游戏主页面，包含：
- 游戏状态管理（分数、生命、游戏状态）
- 游戏对象（球、挡板、砖块）
- 碰撞检测逻辑
- Canvas 渲染逻辑
- 手势控制

### 游戏循环

游戏通过不断调用 `updateGame()` 和重绘 Canvas 来实现动画效果：
1. 更新球的位置
2. 检测碰撞
3. 更新游戏状态
4. 重新绘制画面

## 许可证

Apache-2.0
