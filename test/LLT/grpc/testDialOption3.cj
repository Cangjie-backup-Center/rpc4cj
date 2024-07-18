// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.time.Duration

main (): Int64{
    var dia = DialOptions()
    var failntd = withBlock()
    failntd.apply(dia)
    var wt = withWriteBufferSize(12)
    wt.apply(dia)
    var wiw = withUserAgent("asde")
    wiw.apply(dia)
    var dd = withTimeout(Duration.nanosecond*(0))
    dd.apply(dia)
    withReturnConnectionError()
    withNoProxy()
    withMaxHeaderListSize(4)
    withInsecure()
    withDisableServiceConfig()
    withDisableRetry()
    withDisableHealthCheck()
    withDefaultServiceConfig("sadas")
    println("true")
    return 0
}