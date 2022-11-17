package net.url

from std import unicode.*
import exceptions.*

public struct URL {
    public var Scheme: String = ""
    public var Opaque: String = ""    // encoded opaque data
    public var User: Userinfo =  Userinfo() // username and password information
    public var Host: String = ""    // host or host:port
    public var Path: String = ""    // path (relative paths may omit leading slash)
    public var RawPath: String = ""    // encoded path hint (see EscapedPath method)
    public var ForceQuery: Bool = false // append a query ('?') even if RawQuery is empty
    public var RawQuery: String = ""    // encoded query values, without '?'
    public var Fragment: String = ""    // fragment for references, without '#'
    public var RawFragment: String = ""    // encoded fragment hint (see EscapedFragment method)
}

/**
 * The Userinfo type is an immutable encapsulation of username and
 * password details for a URL. An existing Userinfo value is guaranteed
 * to have a username set (potentially empty, as allowed by RFC 2396),
 * and optionally a password.
 */
public struct Userinfo {
    var username: String = ""
    var password: String = ""
    var passwordSet: Bool = false
}

/**
 * Parse parses a raw url into a URL structure.
 * The url may be relative (a path, without a host) or absolute
 * (starting with a scheme). Trying to parse a hostname and path
 * without a scheme is invalid but may not necessarily return an
 * error, due to parsing ambiguities.
 */
public func Parse(rawURL: String): URL {
    // Cut off #frag    
    var (u,frag,_) = cut(rawURL, "#")
    // parse String to URL
    var url = parse(u, false)
    if (frag.isEmpty()) {
        return url
    }
    url.Fragment = frag
    return url
}

/*
 * The Function is cut url
 * Cut slices s around the first instance of sep,
 * returning the text before and after sep.
 * The found result reports whether sep appears in s.
 * If sep does not appear in s, cut returns s, "", false.
 */
public func cut(s: String, sep: String): (String, String, Bool) {
    var i = s.indexOf(sep)
    match (i) {
        case Some(v) => return (s[..v], s[v+sep.size..], true)
        case None => return (s, "", false)
    }
}


/**
 * parse parses a URL from a string in one of two contexts. If
 * viaRequest is true, the URL is assumed to have arrived via an HTTP request,
 * in which case only absolute URLs or path-absolute relative URLs are allowed.
 * If viaRequest is falsetring, all forms of relative URLs are allowed.
 */
public func parse(rawURL: String, viaRequest: Bool): URL {
    var err: GrpcError
    if (stringContainsCTLByte(rawURL)) {
        throw Exception("net/url: invalid control character in URL")
    }
    if (rawURL == "" && viaRequest) {
        throw Exception("empty url")
    }
    var url = URL()
    if (rawURL == "*") {
        url.Path = "*"
        return url
    }
    // Split off possible leading "http:", "mailto:", etc.
    // Cannot contain escaped characters.
    var (scheme, rest) = getScheme(rawURL)
    url.Scheme = scheme.toAsciiLower()
    if (! (rest[0] == '/')) {
        throw Exception("first path segment in URL is not '/'") 
    }
    if (url.Scheme != "" || !viaRequest && !(rest[..3] == "///") && !(rest[..2] == "//")) {
        var authority: String
        authority = rest[2..]
        var i = authority.indexOf('/').getOrThrow()
        if (i >= 0) {
            rest = authority[i..]
            authority = authority[..i]
        }
    }
    // Set Path and, RawPath.
    // RawPath is a hint of the encoding of Path. We don't want to set it if
    // the default escaping of Path is equivalent, to help make sure that people
    // don't rely on it in general.
    url.Path = rest
    url.RawPath = rawURL
    return url
}

/*
 * stringContainsCTLByte reports whether s contains any ASCII control character.
 */
func stringContainsCTLByte(s: String): Bool {
    var i = 0
    while (i < s.size) {
        var b = s[i]
        if (b < ' ' || b =='\u{127}') {
            return true
        }
        i++
    }
    return false
}

/**
 * Maybe rawURL is of the form scheme:path.
 * (Scheme must be [a-zA-Z][a-zA-Z0-9+-.]*)
 * If so, return scheme, path; else return "", rawURL.
 */
public func getScheme(rawURL: String): (String, String) {
    var i = 0
    while (i < rawURL.size) {
        var c = rawURL[i]
        if ('a' <= c && c <= 'z' || 'A' <= c && c <= 'Z') {
            i++
            continue 
        }
        else if ('0' <= c && c <= '9' || c == '+' || c == '-' || c == '.') {
            if (i == 0) {
                throw Exception("scheme firest character cannot be ${c}")
            }
            i++
            continue
        }
        else if (c == ':') {
            if (i == 0) {
                throw Exception("missing protocol scheme")
            }
            return (rawURL[..i], rawURL[i+1..])
        } else {
            throw Exception("scheme encountered an invalid character ${c}")
        }
    }
    throw Exception("scheme encountered an invalid character 2")
}