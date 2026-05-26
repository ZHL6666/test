//
//  Alarm.swift
//  ClockApp
//
//  闹钟数据模型
//

import Foundation

struct Alarm: Identifiable, Codable {
    var id = UUID()
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var label: String
    var onlyWorkdays: Bool // 是否只在法定工作日响铃
    var repeatDays: Set<Int> // 重复的星期几 (0=周日, 1=周一, ..., 6=周六)
    
    init(hour: Int, minute: Int, label: String = "", onlyWorkdays: Bool = false, repeatDays: Set<Int> = []) {
        self.hour = hour
        self.minute = minute
        self.isEnabled = true
        self.label = label
        self.onlyWorkdays = onlyWorkdays
        self.repeatDays = repeatDays
    }
    
    var timeString: String {
        return String(format: "%02d:%02d", hour, minute)
    }
    
    var displayLabel: String {
        if onlyWorkdays {
            return "工作日 \(label)"
        } else if repeatDays.isEmpty {
            return label.isEmpty ? "一次" : label
        } else {
            let days = ["日", "一", "二", "三", "四", "五", "六"]
            let dayStr = repeatDays.sorted().map { days[$0] }.joined(separator: ",")
            return label.isEmpty ? dayStr : "\(label) (\(dayStr))"
        }
    }
}
