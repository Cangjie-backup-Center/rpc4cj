// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import resolver.*

main() {
    try {
        unregisterForTesting("ajgdsjh")
    } catch(e: Exception) {
        println(e.message)
        return 0
    }
    return 1
}