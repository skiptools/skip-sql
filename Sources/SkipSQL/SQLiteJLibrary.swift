// Copyright 2023–2026 Skip
// SPDX-License-Identifier: MPL-2.0
#if SKIP
import Foundation
import OSLog
import SkipFFI
import SkipSQLCore

/// A concrete implementation of the `SQLiteLibrary` interface that declares `external` methods to use [JNA Direct Mapping](https://github.com/java-native-access/jna/blob/master/www/DirectMapping.md) to cache native method lookups.
///
/// `sqlite3_expanded_sql` and `sqlite3_trace_v2` use lazy JNA lookup because they are missing on Android 7 (SQLite 3.9).
internal final class SQLiteJNALibrary : SQLiteLibrary {
    static let shared = SQLiteJNALibrary()

    private static var expandedSqlFn: com.sun.jna.Function? = nil
    private static var expandedSqlUnavailable = false
    private static var traceV2Fn: com.sun.jna.Function? = nil
    private static var traceV2Unavailable = false

    /// The library that `init` registered against: `sqlite3` where it exists (macOS/Linux), else the process (Android's `libsqlite.so`)
    private static func nativeLibrary() -> com.sun.jna.NativeLibrary {
        com.sun.jna.Native.getNativeLibrary((SQLiteJNALibrary.self as kotlin.reflect.KClass).java)
    }

    private init() {
        do {
            com.sun.jna.Native.register((SQLiteJNALibrary.self as kotlin.reflect.KClass).java, "sqlite3")
        } catch let error as java.lang.UnsatisfiedLinkError { // "Unable to load library 'sqlite3'"
            com.sun.jna.Native.register((SQLiteJNALibrary.self as kotlin.reflect.KClass).java, nil as String?)
        }
    }

    /* SKIP INSERT: external */ func sqlite3_sleep(_ duration: Int32) -> Int32
    /* SKIP INSERT: external override */ public func sqlite3_open(_ filename: String, _ ppDb: sqlite3_openarg?) -> Int32
    /* SKIP INSERT: external override */ public func sqlite3_open_v2(_ filename: String, _ ppDb: sqlite3_openarg?, _ flags: Int32, _ vfs: String?) -> Int32
    /* SKIP INSERT: external */ func sqlite3_close(_ db: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_errcode(_ db: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_errmsg(_ db: OpaquePointer) -> sqlite3_cstring_ptr?
    /* SKIP INSERT: external */ func sqlite3_last_insert_rowid(_ db: OpaquePointer) -> Int64
    /* SKIP INSERT: external */ func sqlite3_total_changes(_ db: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_changes(_ db: OpaquePointer) -> Int32
    // /* SKIP INSERT: external */ func sqlite3_total_changes64(_ db: OpaquePointer) -> Int64
    // /* SKIP INSERT: external */ func sqlite3_changes64(_ db: OpaquePointer) -> Int64 // unavailable on Android
    /* SKIP INSERT: external */ func sqlite3_interrupt(_ db: OpaquePointer)
    /* SKIP INSERT: external override */ public func sqlite3_exec(_ db: OpaquePointer, _ sql: String, _ callback: sqlite3_callback?, _ pArg: UnsafeMutableRawPointer?, _ errmsg: sqlite_error_ptr?) -> Int32
    /* SKIP INSERT: external override */ public func sqlite3_prepare_v2(_ db: OpaquePointer, _ sql: String, _ nBytes: Int32, _ ppStmt: sqlite3_openarg, _ tail: sqlite_tail_ptr?) -> Int32
    /* SKIP INSERT: external */ func sqlite3_step(_ stmt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_finalize(_ stmt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_reset(_ stmt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_column_count(_ stmt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_parameter_count(_ stmnt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_parameter_name(_ stmnt: OpaquePointer, _ columnIndex: Int32) -> sqlite3_cstring_ptr?
    /* SKIP INSERT: external */ func sqlite3_bind_parameter_index(_ stmnt: OpaquePointer, _ name: String) -> Int32
    /* SKIP INSERT: external */ func sqlite3_clear_bindings(_ stmnt: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_column_name(_ stmt: OpaquePointer!, _ columnIndex: Int32) -> sqlite3_cstring_ptr?
    // /* SKIP INSERT: external */ func sqlite3_column_database_name(_ stmt: OpaquePointer, _ columnIndex: Int32) -> sqlite3_cstring_ptr? // unavailable on Android
    // /* SKIP INSERT: external */ func sqlite3_column_origin_name(_ stmt: OpaquePointer, _ columnIndex: Int32) -> sqlite3_cstring_ptr?
    /* SKIP INSERT: external */ func sqlite3_column_decltype(_ stmt: OpaquePointer, _ columnIndex: Int32) -> sqlite3_cstring_ptr?
    /* SKIP INSERT: external */ func sqlite3_sql(_ stmt: OpaquePointer) -> sqlite3_cstring_ptr?

    func sqlite3_expanded_sql(_ stmt: OpaquePointer) -> sqlite3_cstring_mutptr? {
        if expandedSqlUnavailable { return nil }
        if let fn = expandedSqlFn {
            return fn.invoke((com.sun.jna.Pointer.self as kotlin.reflect.KClass).java, kotlin.arrayOf(stmt)) as? OpaquePointer
        } else {
            do {
                let fn = SQLiteJNALibrary.nativeLibrary().getFunction("sqlite3_expanded_sql")
                expandedSqlFn = fn
                return fn.invoke((com.sun.jna.Pointer.self as kotlin.reflect.KClass).java, kotlin.arrayOf(stmt)) as? OpaquePointer
            } catch let _ as java.lang.UnsatisfiedLinkError {
                expandedSqlUnavailable = true
                return nil
            }
        }
    }

    /* SKIP INSERT: external */ func sqlite3_db_handle(_ stmt: OpaquePointer) -> OpaquePointer
    /* SKIP INSERT: external */ func sqlite3_bind_null(_ stmt: OpaquePointer, _ paramIndex: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_int(_ stmt: OpaquePointer, _ paramIndex: Int32, _ value: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_int64(_ stmt: OpaquePointer, _ paramIndex: Int32, _ value: Int64) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_double(_ stmt: OpaquePointer, _ paramIndex: Int32, _ value: Double) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_text(_ stmt: OpaquePointer, _ paramIndex: Int32, _ value: String, _ length: Int32, _ destructor: sqlite3_destructor_type) -> Int32
    /* SKIP INSERT: external override */ public func sqlite3_bind_blob(_ stmt: OpaquePointer, _ paramIndex: Int32, _ value: UnsafeRawPointer?, _ length: Int32, _ destructor: sqlite3_destructor_type) -> Int32
    /* SKIP INSERT: external */ func sqlite3_bind_zeroblob(_ stmt: OpaquePointer, _ paramIndex: Int32, _ length: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_column_type(_ stmt: OpaquePointer, _ columnIndex: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_column_int(_ stmt: OpaquePointer, _ columnIndex: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_column_int64(_ stmt: OpaquePointer, _ columnIndex: Int32) -> Int64
    /* SKIP INSERT: external */ func sqlite3_column_double(_ stmt: OpaquePointer, _ columnIndex: Int32) -> Double
    /* SKIP INSERT: external */ func sqlite3_column_text(_ stmt: OpaquePointer, _ columnIndex: Int32) -> sqlite3_uint8_ptr?
    /* SKIP INSERT: external */ func sqlite3_column_blob(_ stmt: OpaquePointer, _ columnIndex: Int32) -> UnsafeRawPointer?
    /* SKIP INSERT: external */ func sqlite3_column_bytes(_ stmt: OpaquePointer, _ columnIndex: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_backup_init(_ destDb: OpaquePointer, _ destName: String, _ sourceDb: OpaquePointer?, _ sourceName: String) -> OpaquePointer
    /* SKIP INSERT: external */ func sqlite3_backup_step(_ backup: OpaquePointer, _ pages: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_backup_finish(_ backup: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_backup_remaining(_ backup: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_backup_pagecount(_ backup: OpaquePointer) -> Int32
    /* SKIP INSERT: external */ func sqlite3_initialize() -> Int32
    /* SKIP INSERT: external */ func sqlite3_shutdown() -> Int32
    /* SKIP INSERT: external */ func sqlite3_libversion() -> sqlite3_cstring_ptr?
    /* SKIP INSERT: external */ func sqlite3_libversion_number() -> Int32
    /* SKIP INSERT: external */ func sqlite3_extended_result_codes(_ db: OpaquePointer, _ on: Int32) -> Int32
    /* SKIP INSERT: external */ func sqlite3_free(_ ptr: OpaquePointer)
    /* SKIP INSERT: external */ func sqlite3_db_mutex(_ db: OpaquePointer?) -> OpaquePointer?
    /* SKIP INSERT: external */ func sqlite3_mutex_free(_ lock: OpaquePointer?)
    /* SKIP INSERT: external */ func sqlite3_mutex_enter(_ lock: OpaquePointer?)
    /* SKIP INSERT: external */ func sqlite3_mutex_leave(_ lock: OpaquePointer?)
    /* SKIP INSERT: external */ func sqlite3_update_hook(_ db: OpaquePointer?, _ callback: sqlite3_update_hook?, _ pArg: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
    /* SKIP INSERT: external */ func sqlite3_trace(_ db: OpaquePointer?, _ callback: sqlite3_legacy_trace_hook?, _ pArg: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?

    func sqlite3_trace_v2(_ db: OpaquePointer?, _ mask: sqlite3_unsigned, _ callback: sqlite3_trace_hook?, _ pCtx: UnsafeMutableRawPointer?) -> Int32 {
        if traceV2Unavailable { return 1 }
        if let fn = traceV2Fn {
            return fn.invoke(java.lang.Integer.TYPE, kotlin.arrayOf(db, mask, callback, pCtx)) as! Int32
        } else {
            do {
                let fn = SQLiteJNALibrary.nativeLibrary().getFunction("sqlite3_trace_v2")
                traceV2Fn = fn
                return fn.invoke(java.lang.Integer.TYPE, kotlin.arrayOf(db, mask, callback, pCtx)) as! Int32
            } catch let _ as java.lang.UnsatisfiedLinkError {
                traceV2Unavailable = true
                return 1
            }
        }
    }
}

#endif
