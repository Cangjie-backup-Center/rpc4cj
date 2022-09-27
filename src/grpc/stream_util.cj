package grpc

/*
 * If the input md contains invalid keys or values, Validate returns an error.
 * If the title is not a pseudo title, check the following:
 *  - The title name must contain one or more characters [0-9 a-z_ -.] in this set.
 *  - If the title name ends with the suffix "- bin", the title value will not be validated.
 *  - Otherwise, the header value must contain one or more characters in the set [% x20 -% x7E].
 */
public func validate(md: HashMap<String, Array<String>>): String {
    for ((k, vals) in md) {
        if (k[0] == ':') {
            continue
        }
        for (c in k) {
            if (!(c >= 'a' && c <= 'z') && !(c >= '0' && c <= '9') && c != '.' && c != '-' && c != '_') {
                return "header key ${k} contains illegal characters not in [0-9a-z-_.]"
            }
        }
        if (k.endsWith("-bin")) {
            continue
        }
        for (str in vals) {
            if (hasNotPrintable(str)) {
                return "header key ${k} contains value with non-printable ASCII characters"
            }
        }
    }
    return ""
}

//If msg contains any characters not in 0x20-0x7E(32-126)/(' ' - '`'), return true
func hasNotPrintable(msg: String): Bool {
    for (c in msg) {
        if (c < ' ' || c > '`') {
            return true
        }
    }
    return false
}
