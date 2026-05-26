# iOS 时钟应用 - 支持法定工作日闹钟

这是一个使用 SwiftUI 开发的 iOS 时钟应用，类似于安卓手机的时钟功能，特色是支持设置只在法定工作日响铃的闹钟。

## 功能特性

### 1. 实时时钟显示
- 显示当前时间（时：分:秒）
- 显示当前日期和星期
- 显示今天是否为工作日/休息日

### 2. 闹钟管理
- **添加闹钟**：设置小时和分钟
- **编辑闹钟**：修改已有闹钟的时间
- **删除闹钟**：滑动删除不需要的闹钟
- **启用/禁用**：快速切换闹钟状态

### 3. 重复设置
- **仅工作日模式**：闹钟只在法定工作日响铃，自动跳过周末和法定节假日
- **自定义重复**：可以选择在一周中的特定几天响铃
- **一次响铃**：只响一次，不重复

### 4. 法定工作日支持
- 内置中国法定节假日安排（需要定期更新）
- 自动识别调休工作日（即使是周末也会响铃）
- 自动识别节假日（即使是工作日也不会响铃）

## 项目结构

```
ClockApp/
├── ClockApp.xcodeproj/          # Xcode 项目文件
└── ClockApp/
    ├── ClockApp.swift           # 应用入口
    ├── ContentView.swift        # 主界面视图
    ├── AddAlarmView.swift       # 添加/编辑闹钟视图
    ├── Alarm.swift              # 闹钟数据模型
    ├── AlarmManager.swift       # 闹钟管理器
    ├── WorkdayManager.swift     # 法定工作日管理器
    └── Info.plist               # 应用配置文件
```

## 核心代码说明

### Alarm 数据模型
```swift
struct Alarm {
    var id = UUID()
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var label: String
    var onlyWorkdays: Bool      // 是否只在法定工作日响铃
    var repeatDays: Set<Int>    // 重复的星期几
}
```

### WorkdayManager 工作日管理
```swift
class WorkdayManager {
    // 判断指定日期是否为法定工作日
    func isWorkday(_ date: Date) -> Bool
    
    // 判断今天是否为法定工作日
    func isTodayWorkday() -> Bool
    
    // 获取下一个工作日
    func nextWorkday(from date: Date) -> Date?
}
```

### AlarmManager 闹钟调度
```swift
class AlarmManager {
    // 添加闹钟
    func addAlarm(_ alarm: Alarm)
    
    // 调度闹钟（根据是否工作日模式创建不同的通知触发器）
    func scheduleAlarm(_ alarm: Alarm)
    
    // 为工作日闹钟创建调度
    func scheduleWorkdayAlarms(alarm: Alarm, content: UNMutableNotificationContent)
}
```

## 使用方法

### 在 Xcode 中打开
1. 用 Xcode 15.0+ 打开 `ClockApp.xcodeproj`
2. 选择目标设备（iPhone 或模拟器）
3. 点击运行按钮

### 添加工作日闹钟
1. 点击主界面右上角的"+"按钮
2. 设置闹钟时间
3. 开启"仅工作日"开关
4. 可选：添加闹钟标签
5. 点击"保存"

### 更新节假日数据
在实际应用中，应该：
1. 调用网络 API 获取最新的法定节假日安排
2. 解析并更新到 `WorkdayManager` 的缓存中
3. 重新调度所有工作日闹钟

推荐的 API：
- https://api.apihubs.com/holiday/
- https://github.com/NateScarlet/holiday-cn

## 系统要求

- iOS 15.0+
- Xcode 15.0+
- Swift 5.0+

## 注意事项

1. **通知权限**：首次使用时需要授予通知权限
2. **后台运行**：iOS 限制后台运行，闹钟依赖系统通知
3. **节假日更新**：需要定期更新节假日数据以确保准确性
4. **测试建议**：在真实设备上测试闹钟功能

## 扩展建议

1. **网络同步**：添加网络 API 自动获取最新节假日安排
2. **铃声选择**：允许用户自定义闹钟铃声
3. **贪睡功能**：添加 snooze 功能
4. **音量渐变**：闹钟铃声逐渐增大
5. **统计功能**：显示起床时间统计
6. **多语言支持**：添加更多语言本地化

## 许可证

MIT License
