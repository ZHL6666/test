//
//  WorkdayManager.swift
//  ClockApp
//
//  法定工作日管理器 - 处理中国法定节假日和工作日安排
//

import Foundation

class WorkdayManager {
    static let shared = WorkdayManager()
    
    // 缓存的节假日数据 (日期 -> 是否工作日)
    private var holidayCache: [String: Bool] = [:]
    
    private init() {
        loadHolidayData()
    }
    
    /// 加载节假日数据
    /// 在实际应用中，这里应该从网络API获取最新的法定节假日安排
    /// 或者从本地配置文件读取
    private func loadHolidayData() {
        // 示例数据：2024年部分节假日安排
        // 格式：YYYY-MM-DD -> true(工作日), false(休息日)
        
        // 2024年元旦：1月1日放假，与周末连休
        holidayCache["2024-01-01"] = false
        
        // 2024年春节：2月10日至17日放假调休，共8天
        // 2月4日(星期日)、2月18日(星期日)上班
        for day in 10...17 {
            holidayCache["2024-02-\(String(format: "%02d", day))"] = false
        }
        holidayCache["2024-02-04"] = true  // 调休上班
        holidayCache["2024-02-18"] = true  // 调休上班
        
        // 2024年清明节：4月4日至6日放假调休，共3天
        holidayCache["2024-04-04"] = false
        holidayCache["2024-04-05"] = false
        holidayCache["2024-04-06"] = false
        holidayCache["2024-04-07"] = true  // 调休上班
        
        // 2024年劳动节：5月1日至5日放假调休，共5天
        for day in 1...5 {
            holidayCache["2024-05-0\(day)"] = false
        }
        holidayCache["2024-04-28"] = true  // 调休上班
        holidayCache["2024-05-11"] = true  // 调休上班
        
        // 2024年端午节：6月10日放假，与周末连休
        holidayCache["2024-06-10"] = false
        
        // 2024年中秋节：9月15日至17日放假调休，共3天
        for day in 15...17 {
            holidayCache["2024-09-\(String(format: "%02d", day))"] = false
        }
        holidayCache["2024-09-14"] = true  // 调休上班
        
        // 2024年国庆节：10月1日至7日放假调休，共7天
        for day in 1...7 {
            holidayCache["2024-10-0\(day)"] = false
        }
        holidayCache["2024-09-29"] = true  // 调休上班
        holidayCache["2024-10-12"] = true  // 调休上班
        
        // 添加更多年份的数据...
    }
    
    /// 判断指定日期是否为法定工作日
    /// - Parameter date: 要判断的日期
    /// - Returns: true表示是工作日，false表示是休息日
    func isWorkday(_ date: Date) -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateStr = dateFormatter.string(from: date)
        
        // 首先检查缓存中是否有该日期的特殊安排
        if let isWorkday = holidayCache[dateStr] {
            return isWorkday
        }
        
        // 如果没有特殊安排，则按照常规周末判断
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        
        // 1=周日, 7=周六，其余为工作日
        return weekday != 1 && weekday != 7
    }
    
    /// 判断今天是否为法定工作日
    func isTodayWorkday() -> Bool {
        return isWorkday(Date())
    }
    
    /// 获取下一个工作日
    func nextWorkday(from date: Date = Date()) -> Date? {
        var currentDate = date
        let calendar = Calendar.current
        
        // 最多查找365天
        for _ in 0..<365 {
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
            if isWorkday(currentDate) {
                return currentDate
            }
        }
        
        return nil
    }
    
    /// 更新节假日数据 (从网络获取)
    func updateHolidayData(completion: @escaping (Bool) -> Void) {
        // 在实际应用中，这里应该调用API获取最新的节假日安排
        // 例如：https://api.apihubs.com/holiday/ 等
        
        // 模拟网络请求延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // 假设更新成功
            completion(true)
        }
    }
}
