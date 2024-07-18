/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the Http2Exception class.
 */

package rpc4cj.http2.buffer

internal import std.log.LogLevel
internal import std.log.Logger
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
    protected var h2level: LogLevel = OFF
    protected let queue = SyncQueue<(LogLevel, String)>()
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
                let (thatLevel, msg) = queue.poll()
                let time = DateTime.now()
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
        this.queue.put((TRACE, msg))
    }
    public func debug(msg: String): Unit {
        this.queue.put((DEBUG, msg))
    }
    public func info(msg: String): Unit {
        this.queue.put((INFO, msg))
    }
    public func warn(msg: String): Unit {
        this.queue.put((WARN, msg))
    }
    public func error(msg: String): Unit {
        this.queue.put((ERROR, msg))
    }
    public func log(level: LogLevel, msg: String): Unit {
        this.queue.put((level, msg))
    }
    public func close(): Unit {
        try {
            opening.store(false)
            this.queue.put((OFF, ""))
        } catch (e: Exception) {
            ()
        }
    }
}

