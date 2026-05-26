//
//  ContentView.swift
//  ClockApp
//
//  主界面视图 - 显示时钟和闹钟列表
//

import SwiftUI

struct ContentView: View {
    @StateObject private var alarmManager = AlarmManager.shared
    @State private var showingAddAlarm = false
    @State private var currentTime = Date()
    @State private var isTodayWorkday = WorkdayManager.shared.isTodayWorkday()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 时钟显示
                ClockView(currentTime: currentTime, isTodayWorkday: isTodayWorkday)
                    .padding(.top, 20)
                
                // 闹钟列表
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("闹钟")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Button(action: {
                            showingAddAlarm = true
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    if alarmManager.alarms.isEmpty {
                        Text("暂无闹钟")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 30)
                    } else {
                        ForEach(alarmManager.alarms) { alarm in
                            AlarmRowView(alarm: alarm, alarmManager: alarmManager)
                        }
                        .onDelete(perform: deleteAlarms)
                    }
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                .cornerRadius(10)
                
                Spacer()
            }
            .navigationTitle("时钟")
            .onReceive(timer) { time in
                currentTime = time
                // 每天凌晨检查是否需要更新工作日闹钟
                if time.hour == 0 && time.minute == 0 {
                    isTodayWorkday = WorkdayManager.shared.isTodayWorkday()
                    alarmManager.rescheduleWorkdayAlarms()
                }
            }
            .sheet(isPresented: $showingAddAlarm) {
                AddAlarmView(alarmManager: alarmManager)
            }
        }
    }
    
    func deleteAlarms(at offsets: IndexSet) {
        for index in offsets {
            alarmManager.deleteAlarm(alarmManager.alarms[index])
        }
    }
}

// MARK: - 时钟视图
struct ClockView: View {
    let currentTime: Date
    let isTodayWorkday: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            Text(currentTime, formatter: timeFormatter)
                .font(.system(size: 80, weight: .thin, design: .rounded))
                .monospacedDigit()
            
            Text(currentTime, formatter: dateFormatter)
                .font(.title3)
                .foregroundColor(.secondary)
            
            HStack {
                Image(systemName: isTodayWorkday ? "briefcase.fill" : "house.fill")
                    .foregroundColor(isTodayWorkday ? .blue : .orange)
                Text(isTodayWorkday ? "工作日" : "休息日")
                    .font(.headline)
                    .foregroundColor(isTodayWorkday ? .blue : .orange)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(radius: 3)
        }
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
}

// MARK: - 闹钟行视图
struct AlarmRowView: View {
    let alarm: Alarm
    @ObservedObject var alarmManager: AlarmManager
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(alarm.timeString)
                    .font(.title)
                    .fontWeight(.semibold)
                
                Text(alarm.displayLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: Binding(
                get: { alarm.isEnabled },
                set: { _ in alarmManager.toggleAlarm(alarm) }
            ))
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
}

#Preview {
    ContentView()
}
