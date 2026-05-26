//
//  AlarmManager.swift
//  ClockApp
//
//  闹钟管理器 - 处理闹钟的调度、触发和管理
//

import Foundation
import UserNotifications

class AlarmManager: ObservableObject {
    static let shared = AlarmManager()
    
    @Published var alarms: [Alarm] = []
    private let userNotificationCenter = UNUserNotificationCenter.current()
    
    private init() {
        loadAlarms()
        requestNotificationPermission()
    }
    
    /// 请求通知权限
    func requestNotificationPermission() {
        userNotificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("通知权限请求失败：\(error.localizedDescription)")
            }
        }
    }
    
    /// 加载已保存的闹钟
    func loadAlarms() {
        if let data = UserDefaults.standard.data(forKey: "alarms"),
           let decoded = try? JSONDecoder().decode([Alarm].self, from: data) {
            alarms = decoded
        }
    }
    
    /// 保存闹钟列表
    func saveAlarms() {
        if let encoded = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(encoded, forKey: "alarms")
        }
    }
    
    /// 添加新闹钟
    func addAlarm(_ alarm: Alarm) {
        alarms.append(alarm)
        saveAlarms()
        scheduleAlarm(alarm)
    }
    
    /// 更新闹钟
    func updateAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            // 取消旧的调度
            unscheduleAlarm(alarms[index])
            
            alarms[index] = alarm
            saveAlarms()
            
            // 重新调度
            if alarm.isEnabled {
                scheduleAlarm(alarm)
            }
        }
    }
    
    /// 删除闹钟
    func deleteAlarm(_ alarm: Alarm) {
        unscheduleAlarm(alarm)
        alarms.removeAll { $0.id == alarm.id }
        saveAlarms()
    }
    
    /// 切换闹钟启用状态
    func toggleAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index].isEnabled.toggle()
            saveAlarms()
            
            if alarms[index].isEnabled {
                scheduleAlarm(alarms[index])
            } else {
                unscheduleAlarm(alarms[index])
            }
        }
    }
    
    /// 调度闹钟
    func scheduleAlarm(_ alarm: Alarm) {
        guard alarm.isEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "闹钟响铃"
        content.body = alarm.label.isEmpty ? "该起床了！" : alarm.label
        content.sound = .default
        
        // 创建触发器
        var dateComponents = DateComponents()
        dateComponents.hour = alarm.hour
        dateComponents.minute = alarm.minute
        dateComponents.second = 0
        
        if alarm.onlyWorkdays {
            // 只在法定工作日响铃
            // 需要为每个工作日创建单独的触发器
            scheduleWorkdayAlarms(alarm: alarm, content: content)
        } else if !alarm.repeatDays.isEmpty {
            // 在指定的星期几响铃
            for weekday in alarm.repeatDays {
                var components = dateComponents
                components.weekday = weekday + 1 // iOS中weekday: 1=周日, 7=周六
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                let request = UNNotificationRequest(
                    identifier: "\(alarm.id.uuidString)_\(weekday)",
                    content: content,
                    trigger: trigger
                )
                
                userNotificationCenter.add(request) { error in
                    if let error = error {
                        print("添加闹钟通知失败：\(error.localizedDescription)")
                    }
                }
            }
        } else {
            // 只响一次
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(
                identifier: alarm.id.uuidString,
                content: content,
                trigger: trigger
            )
            
            userNotificationCenter.add(request) { error in
                if let error = error {
                    print("添加闹钟通知失败：\(error.localizedDescription)")
                }
            }
        }
    }
    
    /// 为工作日闹钟创建调度
    private func scheduleWorkdayAlarms(alarm: Alarm, content: UNMutableNotificationContent) {
        // 清理旧的工作日闹钟
        let idsToRemove = alarms.filter { $0.id == alarm.id }.map { "\($0.id.uuidString)_workday" }
        
        // 为未来7天的每个工作日创建触发器
        let calendar = Calendar.current
        var currentDate = Date()
        
        for _ in 0..<7 {
            if WorkdayManager.shared.isWorkday(currentDate) {
                var dateComponents = calendar.dateComponents([.year, .month, .day], from: currentDate)
                dateComponents.hour = alarm.hour
                dateComponents.minute = alarm.minute
                dateComponents.second = 0
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(alarm.id.uuidString)_workday_\(currentDate.timeIntervalSince1970)",
                    content: content,
                    trigger: trigger
                )
                
                userNotificationCenter.add(request) { error in
                    if let error = error {
                        print("添加工作日闹钟通知失败：\(error.localizedDescription)")
                    }
                }
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
    }
    
    /// 取消闹钟调度
    func unscheduleAlarm(_ alarm: Alarm) {
        // 获取所有相关的通知标识符
        var identifiers: [String] = []
        
        if alarm.onlyWorkdays {
            // 获取所有工作日闹钟
            identifiers.append("\(alarm.id.uuidString)_workday")
        } else if !alarm.repeatDays.isEmpty {
            // 获取所有重复日的闹钟
            for weekday in alarm.repeatDays {
                identifiers.append("\(alarm.id.uuidString)_\(weekday)")
            }
        } else {
            identifiers.append(alarm.id.uuidString)
        }
        
        userNotificationCenter.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    /// 检查并重新调度工作日的闹钟
    func rescheduleWorkdayAlarms() {
        for alarm in alarms where alarm.isEnabled && alarm.onlyWorkdays {
            unscheduleAlarm(alarm)
            scheduleAlarm(alarm)
        }
    }
}
