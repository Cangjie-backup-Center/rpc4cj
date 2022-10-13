// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from std import time.Duration

main (): Int64{
    var dia = DialOptions()
    var failntd = withBlock()
    failntd.apply(dia)
    var wt = withWriteBufferSize(12)
    wt.apply(dia)
    var wiw = withUserAgent("asde")
    wiw.apply(dia)
    var dd = withTimeout(Duration.nanosecond(0))
    dd.apply(dia)
    var wc = withReturnConnectionError()
    var wnp = withNoProxy()
    var wml = withMaxHeaderListSize(4)
    var wi = withInsecure()
    var wdc = withDisableServiceConfig()
    var wdr = withDisableRetry()
    var wdhc = withDisableHealthCheck()
    var wdsc = withDefaultServiceConfig("sadas")
    println("true")
    return 0
}