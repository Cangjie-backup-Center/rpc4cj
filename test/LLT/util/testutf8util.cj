// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*
public import std.collection.*

main (){
    var str: String = ""
    var (num1,num2) = decodeRuneInString(str)
    if (num1 != 65533 || num2 != 0) {
        return 1
    }
    var str2: String = "1218"
    var (num3,num4) = decodeRuneInString(str2)
    if (num3 != 49 || num4 != 1) {
        return 1
    }
    return 0
}