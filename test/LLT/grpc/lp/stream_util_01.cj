// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

main (){
    let md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    let str: String = validate(md)
    if (!str.isEmpty()) {
        return -1
    }

    md.put("!666", Array<String>())
    let str2: String = validate(md)
    if (!str2.contains("illegal characters not in [0-9a-z-_.]")) {
        return -2
    }

    md.clear()
    md.put("xiaoli", Array<String>([String.fromUtf8([28, 54, 54, 54])]))
    let str3: String = validate(md)
    if (!str3.contains("contains value with non-printable ASCII characters")) {
        return -3
    }
    md.clear()
    println(true)
    return 0
}