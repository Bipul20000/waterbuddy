import Foundation
import SQLite3

final class Database {
    static let shared = Database()
    private var db: OpaquePointer?

    private init() {
        openDatabase()
        createTable()
    }

    private func openDatabase() {
        let fileManager = FileManager.default
        guard let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        
        let waterBuddyURL = appSupportURL.appendingPathComponent("WaterBuddy")
        do {
            try fileManager.createDirectory(at: waterBuddyURL, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("[Database] Error creating App Support directory: \(error)")
        }

        let dbURL = waterBuddyURL.appendingPathComponent("waterbuddy.sqlite")
        
        if sqlite3_open(dbURL.path, &db) != SQLITE_OK {
            print("[Database] Error opening database")
        } else {
            print("[Database] Successfully opened database at \(dbURL.path)")
        }
    }

    private func createTable() {
        let createTableString = """
        CREATE TABLE IF NOT EXISTS water_logs(
            id TEXT PRIMARY KEY,
            timestamp REAL
        );
        """
        
        var createTableStatement: OpaquePointer?
        if sqlite3_prepare_v2(db, createTableString, -1, &createTableStatement, nil) == SQLITE_OK {
            if sqlite3_step(createTableStatement) == SQLITE_DONE {
                print("[Database] water_logs table created.")
            } else {
                print("[Database] water_logs table could not be created.")
            }
        } else {
            print("[Database] CREATE TABLE statement could not be prepared.")
        }
        sqlite3_finalize(createTableStatement)
    }

    func insertLog(_ entry: WaterLogEntry) -> Bool {
        let insertStatementString = "INSERT INTO water_logs (id, timestamp) VALUES (?, ?);"
        var insertStatement: OpaquePointer?
        var success = false

        if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {
            let idString = entry.id.uuidString as NSString
            sqlite3_bind_text(insertStatement, 1, idString.utf8String, -1, nil)
            sqlite3_bind_double(insertStatement, 2, entry.timestamp.timeIntervalSince1970)

            if sqlite3_step(insertStatement) == SQLITE_DONE {
                print("[Database] Successfully inserted row.")
                success = true
            } else {
                print("[Database] Could not insert row.")
            }
        } else {
            print("[Database] INSERT statement could not be prepared.")
        }
        sqlite3_finalize(insertStatement)
        return success
    }

    func fetchLogs(for date: Date) -> [WaterLogEntry] {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return [] }

        let queryStatementString = "SELECT id, timestamp FROM water_logs WHERE timestamp >= ? AND timestamp < ?;"
        var queryStatement: OpaquePointer?
        var entries: [WaterLogEntry] = []

        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_double(queryStatement, 1, startOfDay.timeIntervalSince1970)
            sqlite3_bind_double(queryStatement, 2, endOfDay.timeIntervalSince1970)

            while sqlite3_step(queryStatement) == SQLITE_ROW {
                guard let idCString = sqlite3_column_text(queryStatement, 0) else { continue }
                let idString = String(cString: idCString)
                let timestampDouble = sqlite3_column_double(queryStatement, 1)

                if let uuid = UUID(uuidString: idString) {
                    let entry = WaterLogEntry(id: uuid, timestamp: Date(timeIntervalSince1970: timestampDouble))
                    entries.append(entry)
                }
            }
        } else {
            print("[Database] SELECT statement could not be prepared.")
        }
        sqlite3_finalize(queryStatement)
        return entries
    }

    func fetchAllLogs() -> [WaterLogEntry] {
        let queryStatementString = "SELECT id, timestamp FROM water_logs ORDER BY timestamp DESC;"
        var queryStatement: OpaquePointer?
        var entries: [WaterLogEntry] = []

        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            while sqlite3_step(queryStatement) == SQLITE_ROW {
                guard let idCString = sqlite3_column_text(queryStatement, 0) else { continue }
                let idString = String(cString: idCString)
                let timestampDouble = sqlite3_column_double(queryStatement, 1)

                if let uuid = UUID(uuidString: idString) {
                    let entry = WaterLogEntry(id: uuid, timestamp: Date(timeIntervalSince1970: timestampDouble))
                    entries.append(entry)
                }
            }
        } else {
            print("[Database] SELECT statement could not be prepared.")
        }
        sqlite3_finalize(queryStatement)
        return entries
    }

    func deleteLog(id: UUID) -> Bool {
        let deleteStatementString = "DELETE FROM water_logs WHERE id = ?;"
        var deleteStatement: OpaquePointer?
        var success = false

        if sqlite3_prepare_v2(db, deleteStatementString, -1, &deleteStatement, nil) == SQLITE_OK {
            let idString = id.uuidString as NSString
            sqlite3_bind_text(deleteStatement, 1, idString.utf8String, -1, nil)

            if sqlite3_step(deleteStatement) == SQLITE_DONE {
                print("[Database] Successfully deleted row.")
                success = true
            } else {
                print("[Database] Could not delete row.")
            }
        } else {
            print("[Database] DELETE statement could not be prepared.")
        }
        sqlite3_finalize(deleteStatement)
        return success
    }

    func currentStreak() -> Int {
        let allLogs = fetchAllLogs()
        if allLogs.isEmpty { return 0 }

        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        
        let startOfToday = calendar.startOfDay(for: Date())
        var daysWithLogs: Set<Date> = []
        for log in allLogs {
            daysWithLogs.insert(calendar.startOfDay(for: log.timestamp))
        }

        var currentDay = startOfToday
        var streak = 0

        // If no log today and no log yesterday, streak is broken
        if !daysWithLogs.contains(currentDay) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: currentDay) else { return 0 }
            if !daysWithLogs.contains(yesterday) {
                return 0
            }
            // If they didn't log today but logged yesterday, streak is ongoing from yesterday
            currentDay = yesterday
        }

        // Count backwards consecutive days
        while daysWithLogs.contains(currentDay) {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: currentDay) else { break }
            currentDay = previousDay
        }

        return streak
    }

    func logsForLastNDays(_ n: Int) -> [Date: Int] {
        var result: [Date: Int] = [:]
        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        let today = calendar.startOfDay(for: Date())
        
        for i in 0..<n {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                result[date] = 0
            }
        }
        
        guard let oldestDate = calendar.date(byAdding: .day, value: -(n-1), to: today) else { return result }
        
        let queryStatementString = "SELECT timestamp FROM water_logs WHERE timestamp >= ?;"
        var queryStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_double(queryStatement, 1, oldestDate.timeIntervalSince1970)
            
            while sqlite3_step(queryStatement) == SQLITE_ROW {
                let timestampDouble = sqlite3_column_double(queryStatement, 0)
                let date = Date(timeIntervalSince1970: timestampDouble)
                let startOfDay = calendar.startOfDay(for: date)
                
                if result[startOfDay] != nil {
                    result[startOfDay]! += 1
                }
            }
        } else {
            print("[Database] SELECT statement could not be prepared.")
        }
        sqlite3_finalize(queryStatement)
        
        return result
    }

    deinit {
        if let db = db {
            sqlite3_close(db)
        }
    }
}
