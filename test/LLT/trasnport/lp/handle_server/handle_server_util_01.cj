// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.transport.*
public import rpc4cj.util.*

main (){

    var hostport: String = "127.0.0.1"
    var res = splitHostPort(hostport)//(host, port, err): (String, String, String)
    if (res[2].isEmpty()) {
        println(1)
        return 1
    }

    hostport = "127.0.0.1::50055"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(2)
        return 2
    }

    hostport = "[A01F::0]:8000"
    res = splitHostPort(hostport)
    if (!res[2].isEmpty()) {
        println(3)
        return 3
    }

    hostport = "[A01F::0/:8000"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(4)
        return 4
    }

    hostport = "[A01F::0]"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(5)
        return 5
    }

    hostport = "[A01F::0]::8000"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(6)
        return 6
    }

    hostport = "[A01F::0]8000:"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(7)
        return 7
    }

    hostport = "[[A01F::0]:8000"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(8)
        return 8
    }

    hostport = "[A01F::0]:8000]"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(9)
        return 9
    }

    hostport = "127.0.0.1::50055"
    res = splitHostPort(hostport)
    if (res[2].isEmpty()) {
        println(10)
        return 10
    }

    println("end")

    return 0
}