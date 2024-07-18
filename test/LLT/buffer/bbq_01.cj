// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*

main (){

    let arr: BlockByteQueue = BlockByteQueue(3)

    if (arr.length != 0 || arr.dataSize == 0) {
        println(-1)
        return -1
    }

    arr.appendAll(Array<UInt8>([95, 96, 97, 98, 99, 95, 96, 97, 98, 99]))
    let buf: Array<UInt8> = Array<UInt8>(8, item: 0)
    if (arr.get(buf) == 0) {
        println(-2)
        return -2
    }
    arr.appendAll(Array<UInt8>([95, 96, 97, 98, 99, 95]))
    if (arr.get(buf) == 0) {
        println(-3)
        return -3
    }

    arr.appendAll(Array<UInt8>([95, 96, 97, 98, 99, 95, 96, 97, 98, 99]))
    if (arr.getAll().size == 0) {
        println(-4)
        return -4
    }
    arr.clear()

    println("end")

    return 0
}