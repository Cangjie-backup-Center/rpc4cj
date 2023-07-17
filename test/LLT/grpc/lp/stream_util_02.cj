// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

main (){
    let md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
	md.put(":status", Array<String>(["200"]))
    let str: String = validate(md)
    if (!str.isEmpty()) {
        println(-1)
		return -1
    }

	md.clear()
    md.put("xiaoliceshi-bin", Array<String>(["200"]))
    let str3: String = validate(md)
	if (!str3.isEmpty()) {
        return -3
    }
    return 0
}