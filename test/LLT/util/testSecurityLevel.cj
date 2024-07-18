// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.util.*

main(): Int64 {
    var level1: SecurityLevel = SecurityLevel.InvalidSecurityLevel
    var level2: SecurityLevel = SecurityLevel.NoSecurity
    var level3: SecurityLevel = SecurityLevel.IntegrityOnly
    var level4: SecurityLevel = SecurityLevel.PrivacyAndIntegrity
    if (level1.toString() != "InvalidSecurityLevel") {
        return 1
    }
    if (level2.toString() != "NoSecurity") {
        return 1
    }
    if (level3.toString() != "IntegrityOnly") {
        return 1
    }
    if (level4.toString() != "PrivacyAndIntegrity") {
        return 1
    }
    return 0
}
