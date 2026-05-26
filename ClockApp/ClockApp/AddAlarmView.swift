//
//  AddAlarmView.swift
//  ClockApp
//
//  添加/编辑闹钟视图
//

import SwiftUI

struct AddAlarmView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var alarmManager: AlarmManager
    
    @State private var hour = 7
    @State private var minute = 0
    @State private var label = ""
    @State private var onlyWorkdays = false
    @State private var selectedDays: Set<Int> = []
    
    let weekDays = ["日", "一", "二", "三", "四", "五", "六"]
    
    var body: some View {
        NavigationView {
            Form {
                // 时间选择
                Section(header: Text("时间")) {
                    DatePicker(
                        "时间",
                        selection: Binding(
                            get: {
                                var components = DateComponents()
                                components.hour = hour
                                components.minute = minute
                                return Calendar.current.date(from: components) ?? Date()
                            },
                            set: { newDate in
                                let calendar = Calendar.current
                                hour = calendar.component(.hour, from: newDate)
                                minute = calendar.component(.minute, from: newDate)
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                }
                
                // 标签
                Section(header: Text("标签")) {
                    TextField("闹钟名称 (可选)", text: $label)
                }
                
                // 重复设置
                Section(header: Text("重复")) {
                    Toggle("仅工作日", isOn: $onlyWorkdays)
                    
                    if !onlyWorkdays {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("选择重复的星期")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 12) {
                                ForEach(0..<7, id: \.self) { day in
                                    Button(action: {
                                        if selectedDays.contains(day) {
                                            selectedDays.remove(day)
                                        } else {
                                            selectedDays.insert(day)
                                        }
                                    }) {
                                        Text(weekDays[day])
                                            .font(.headline)
                                            .frame(width: 36, height: 36)
                                            .background(
                                                selectedDays.contains(day)
                                                    ? Color.blue
                                                    : Color.gray.opacity(0.2)
                                            )
                                            .foregroundColor(
                                                selectedDays.contains(day)
                                                    ? .white
                                                    : .primary
                                            )
                                            .clipShape(Circle())
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    } else {
                        Text("闹钟将在法定工作日响铃，周末和法定节假日不会响铃。")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                // 说明信息
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("提示：")
                            .font(.headline)
                        
                        Text("• 开启"仅工作日"后，闹钟会在周一至周五响铃，但会自动跳过国家法定节假日。")
                        
                        Text("• 如果某天是调休的工作日（即使是周末），闹钟也会正常响铃。")
                        
                        Text("• 节假日数据会自动更新，确保闹钟按照最新的放假安排执行。")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .navigationTitle("添加闹钟")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveAlarm()
                        dismiss()
                    }
                }
            }
        }
    }
    
    func saveAlarm() {
        let alarm = Alarm(
            hour: hour,
            minute: minute,
            label: label,
            onlyWorkdays: onlyWorkdays,
            repeatDays: onlyWorkdays ? [] : selectedDays
        )
        
        alarmManager.addAlarm(alarm)
    }
}

#Preview {
    AddAlarmView(alarmManager: AlarmManager.shared)
}
