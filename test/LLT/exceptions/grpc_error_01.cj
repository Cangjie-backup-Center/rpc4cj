// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from protobuf import protobuf.*

main (){

    var err: GrpcErrorMessage = GrpcErrorMessage()
    err.isEmpty()
    //GrpcErrorMessage.fromBytes(ArrayList<Byte>(36))
    let src: BytesReader = SimpleReader()
    //GrpcErrorMessage.fromBytes(src)

    //err = GrpcErrorMessage(2, "has an error")
    err.code = 2
    err.msg = "has an error"
    if (err.isEmpty()) {
        println(-1)
        return -1
    }

    //var err2: GrpcErrorMessage = err.clone()
    //err2.clear()

    let bc: BaseCodec = BaseCodec()

    let m: Message = err
    let arr: Array<Byte> = bc.marshal(m)

    let data: ArrayList<Byte> = ArrayList<Byte>(arr)
    var res: Message = GrpcErrorMessage()
    bc.unmarshal(data, res)

    let str: String = res.toString()
    println(str)

    return 0
}