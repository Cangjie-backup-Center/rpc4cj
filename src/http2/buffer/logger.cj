/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the Http2Exception class.
 */

package rpc4cj.http2.buffer

internal import stdx.log.LogLevel
internal import stdx.log.Logger
internal import stdx.log.LogRecord
internal import stdx.log.Attr
internal import std.io.*
internal import std.fs.*
internal import std.time.*
internal import std.collection.*
internal import std.math.*
internal import std.sync.*
internal import std.console.*

enum logOutput {
    | STREAM(OutputStream)
    | STDOUT

    public func write(out: ToString) {
        match(this) {
            case STDOUT         => Console.stdOut.write(out.toString())
            case STREAM(output) => output.write(out.toString().toArray())
        }
    }
}

// Simple asynchronous log tool
public class Http2Logger <: Logger {
    protected var h2level: LogLevel = LogLevel.OFF
    protected let queue = SyncQueue<LogRecord>()
    protected let opening: AtomicBool = AtomicBool(true)
    private var out: logOutput = STDOUT

    func printERROR(thatLevel: LogLevel, msg: String) {
        match (thatLevel) {
            case ERROR => out.write(msg)
            case _ => return 
        }
    }

    func printWARN(thatLevel: LogLevel, msg: String) {
        match (thatLevel) {
            case ERROR => out.write(msg)
            case WARN => out.write(msg)
            case _ => return 
        }
    }

    func printINFO(thatLevel: LogLevel, msg: String) {
        match (thatLevel) {
            case ALL => return 
            case TRACE => return 
            case DEBUG => return 
            case _ => out.write(msg)
        }
    }

    func printDEBUG(thatLevel: LogLevel, msg: String) {
        match (thatLevel) {
            case ALL => return 
            case TRACE => return 
            case _ => out.write(msg)
        }
    }

    func printTRACE(thatLevel: LogLevel, msg: String) {
        match (thatLevel) {
            case ALL => return 
            case _ => out.write(msg)
        }
    }

    public init() {
        spawn {
            while (opening.load()) {
                let logRecord: LogRecord = queue.poll()
                let thatLevel = logRecord.level
                let msg = logRecord.message
                let time = logRecord.time
                let msg1 = "${time} ${time.nanosecond}"
                match (h2level) {
                    case OFF => ()
                    case ERROR  => printERROR(thatLevel, "${msg1} [${thatLevel}] ${msg}\n")
                    case WARN   => printWARN(thatLevel, "${msg1} [${thatLevel}] ${msg}\n")
                    case INFO   => printINFO(thatLevel, "${msg1} [${thatLevel}] ${msg}\n")
                    case DEBUG  => printDEBUG(thatLevel, "${msg1} [${thatLevel}] ${msg}\n")
                    case TRACE  => printTRACE(thatLevel, "${msg1} [${thatLevel}] ${msg}\n")
                    case ALL    => out.write("${msg1} [${thatLevel}] ${msg}\n")
                }
            }
        }
    }

    public mut prop level: LogLevel {
        get() {
            return this.h2level
        }
        set(value) {
            this.h2level = value
        }
    }
    public func setOutput(output: OutputStream): Unit {
        this.out = STREAM(output)
    }
    public func setOutput(output: File): Unit {
        this.out = STREAM(output)
    }
    public func trace(msg: String): Unit {
        this.queue.put(LogRecord(DateTime.now(), LogLevel.TRACE, msg, Array<Attr>()))
    }
    public func debug(msg: String): Unit {
        this.queue.put(LogRecord(DateTime.now(), LogLevel.DEBUG, msg, Array<Attr>()))
    }
    public func info(msg: String): Unit {
        this.queue.put(LogRecord(DateTime.now(), LogLevel.INFO, msg, Array<Attr>()))
    }
    public func warn(msg: String): Unit {
        this.queue.put(LogRecord(DateTime.now(), LogLevel.WARN, msg, Array<Attr>()))
    }
    public func error(msg: String): Unit {
        this.queue.put(LogRecord(DateTime.now(), LogLevel.ERROR, msg, Array<Attr>()))
    }
    public func log(level: LogLevel, msg: String, attrs: Array<Attr>): Unit {
        this.queue.put(LogRecord(DateTime.now(), level, msg, attrs))
    }
    public func log(level: LogLevel, message: () -> String, attrs: Array<Attr>): Unit {
        let record: LogRecord = LogRecord(DateTime.now(), level, message(), attrs)
        this.queue.put(record)
    }
    public func log(record: LogRecord): Unit {
       var attrs = record.attrs.clone()
        for (i in 0..attrs.size) {
            var attr = attrs[i]
            if (attr[0] == "password") {
                attrs[i] = (attr[0], "***")
            }
        }
        let re = LogRecord(record.time, record.level, record.message, attrs)
        this.queue.put(re)
    }
    public func close(): Unit {
        try {
            opening.store(false)
            this.queue.put(LogRecord(DateTime.now(), LogLevel.OFF, ""))
        } catch (e: Exception) {
            ()
        }
    }
    
    public func isClosed(): Bool {
        return opening.load()
    }
    public func withAttrs(attrs: Array<Attr>): Logger {
        this
    }
}

