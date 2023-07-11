/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the Client class.
 */

package http2.http


from std import collection.*
from encoding import url.*
from net import tls.*
from std import fs.*
from std import io.*
import http2.utils.*
from encoding import json.*
from std import os.posix.*

/**
 * The class is Client
 * @author liyanqing14
 * @since 0.29.3
 */
public open class H1Client {
    private var transport: Option<H1RoundTripper> = Option<H1RoundTripper>.None

    public var checkRedirect: (Request, ArrayList<Request>) -> Unit = defaultCheckRedirect

    public var jar: CookieJar = CookieJar()

    public var timeout: Option<Duration> = None

    public var keepalives:Bool = true

    private var clientReaderList: ArrayList<HttpReader> = ArrayList<HttpReader>()
    private let clientReaderListLock = ReentrantMutex()
    private var httpClientSuspend: AtomicBool = AtomicBool(false)

    private var tlsCfg: ?TlsClientConfig = None
    private var readable: Bool = false
    private var downloadable: Bool = false
    private var filedata: ByteArrayStream = ByteArrayStream()
    private var types: String = ""
    private var downloadpath: String = ""
    private static let maxBodySlurpSize = 2 << 10

    /**
     * The Function is init constructor
     *
     * @since 0.29.3
     */
    public init() {
        spawn {
            var sleepTime: Int64 = TIMEOUT_100ms.toNanoseconds()
            var allSleepTime: Int64 = TIMEOUT_100ms.toNanoseconds() * 100
            while (true) {
                var j: Int64 = 0
                while (j < allSleepTime) {
                    if (httpClientSuspend.load()) {
                        return
                    }
                    sleep(Duration.nanosecond * sleepTime)
                    j += sleepTime
                }
                synchronized(clientReaderListLock) {
                    if (!clientReaderList.isEmpty()) {
                        clientReaderList.removeIf({r: HttpReader => r.isClosed()})
                    }
                }
            }
        }
    }

    public init(cfg: TlsClientConfig) {
        this.tlsCfg = Option<TlsClientConfig>.Some(cfg)
        spawn {
            var sleepTime2: Int64 = TIMEOUT_100ms.toNanoseconds()
            var allSleepTime2: Int64 = TIMEOUT_100ms.toNanoseconds() * 100
            while (true) {
                var n: Int64 = 0
                while (n < allSleepTime2) {
                    if (this.httpClientSuspend.load()) { return }
                    sleep(Duration.nanosecond * sleepTime2)
                    n += sleepTime2
                }
                synchronized(clientReaderListLock) {
                    if (!clientReaderList.isEmpty()) {
                        clientReaderList.removeIf({h: HttpReader => h.isClosed()})
                    }
                }
            }
        }
    }

    // http2
    public init(rt: H1RoundTripper) {
        this.transport = rt
    }

    // http2
    public init(rt: H1RoundTripper, cfg: TlsClientConfig) {
        this(cfg)
        this.transport = rt
    }

    private func checkRequest(req: Request) {
        if (this.httpClientSuspend.load()) {
            throw Exception("Client is suspended")
        }
        if (this.tlsEnabled() && req.url.scheme == "http") {
            throw Exception("The https client can not send http request")
        } else if (!this.tlsEnabled() && req.url.scheme == "https") {
            match (this.transport) {
                case Some(v) => ()
                case _ => throw Exception("The http client can not send https request")
            }
        }
    }

    private func filteRequest(req: Request, icookies: HashMap<String, ArrayList<Cookie>>) {
        if (keepalives) {
            req.header.set("Connection", "keep-alive")
        }else {
            req.header.set("Connection", "close")
        }
        for (c in req.cookies()) {
            if (icookies.contains(c.name)) {
                icookies[c.name].append(c)
            } else {
                icookies.put(c.name,ArrayList([c]))
                ()
            }
        }
    }

    private func doRedirect(req: Request, resp: H1Response, redirectMethod: String, includeBody: Bool,
        clonedHeader: Header, reqs: ArrayList<Request>, icookies: HashMap<String, ArrayList<Cookie>>): Request {
        var ireq = req
        var loc = match (resp.header.get("Location")){
            case Some(v) => v.trim()
            case None => throw HttpResponseException("response missing Location header, status code: ${resp.statusCode}")
        }
        let url = URL.parse(loc)
        let refUrl = ireq.url.resolveURL(url)
        // var host = ""
        // if (ireq.host != "" && ireq.host != ireq.url.host && !url.isAbs()) {
        //     host = ireq.host
        // }
        ireq = reqs[0]
        let redReq = Request(getRequestMethod(redirectMethod), refUrl.toString())
        // redReq.response = resp
        if (includeBody) {
            redReq.body = ireq.body
        }
        if (keepalives) {
            redReq.header.set("Connection", "keep-alive")
        } else {
            redReq.header.set("Connection", "close")
        }
        copyHeader(ireq, redReq, clonedHeader, icookies)
        let ref = refererForURL(reqs[reqs.size - 1].url, redReq.url)
        if (ref != "") {
            redReq.header.set("Referer", ref)
        }
        checkRedirect(redReq, reqs)
        return redReq
    }

    private func doRequest(req: Request): H1Response {
        var ireq = req
        this.checkRequest(ireq)
        var shouldRedirect: Bool = false
        var redirectMethod = ""
        var includeBody = false
        let reqs: ArrayList<Request> = ArrayList<Request>()
        var resp: H1Response = H1Response()
        let icookies: HashMap<String, ArrayList<Cookie>> = HashMap<String, ArrayList<Cookie>>()
        this.filteRequest(ireq, icookies)
        try {
            do {
                if (shouldRedirect) {
                    ireq = doRedirect(ireq, resp, redirectMethod, includeBody, ireq.header.clone(), reqs, icookies)
                }
                reqs.append(ireq)
                let url: URL = ireq.url
                for (cookie in jar.cookies(url)) {
                    ireq.addCookie(cookie)
                }
                match (this.transport) {
                    case Some(trans) =>
                        if (readable) {
                            ireq = parserfile(ireq)
                            ireq.body = filedata.clone()
                            readable = false
                        }
                        if (downloadable) {
                            ireq = parsefile(ireq)
                        }
                        resp = send(ireq, trans)
                    case None =>
                        let socket: SyncSockClient = this.createSocket(ireq)
                        try {
                            var reader = HttpReader(socket, this.timeout)
                            synchronized(clientReaderListLock) {
                                clientReaderList.append(reader)
                            }
                            resp = send(ireq, Transport.getDefault(reader))
                        } catch (e: Exception) {
                            throw e
                        } finally {
                            socket.close()
                        }
                }
                let cookieArr: Array<Cookie> = resp.cookies()
                if (cookieArr.size > 0) {
                    jar.setCookies(url, cookieArr)
                }
                let (should, include, method) = checkResp(ireq.method.toString(), resp, reqs[0])
                shouldRedirect = should
                includeBody = include
                redirectMethod = method
                if (downloadable) {
                    resp = creatFile(resp)
                    downloadable = false
                }
            } while (shouldRedirect)
            return resp
        } catch (e: Exception) {
            throw e
        }
    }

    private func createSocket(request: Request): SyncSockClient {
        var host:String = request.url.hostName
        var port:UInt16 = 80
        match(UInt16.tryParse(request.url.port)) {
            case Some(v) => port = v
            case None =>
                if (request.url.rawPath.startsWith("https")) {
                    port = 443
                } else {
                    port = 80
                }
        }
        //if (request.url.rawurl.startsWith("https")) {
        if (request.url.rawPath.startsWith("https")) {
            match (this.tlsCfg) {
                case Some(v) =>
                    var vv = v
                    vv.verifyMode = VerifyNone
                    var tls: TlsSocket = TlsSocket(TCP, host, port, vv)
                    return SyncSockClient(tls)
                case None =>
                    throw Exception("TlsClientConfig must be set when sending https request.")
            }
        } else {
            var client: Socket = Socket(TCP, host, port)
            client.connect()
            return SyncSockClient(client)
        }
    }

    private func refererForURL(lastReq: URL, newReq: URL): String {
        if (lastReq.scheme == "https" && newReq.scheme == "http") {
            return ""
        }
        var referer = lastReq.toString()
        if ( lastReq.userInfo.username() != "" ) {
            var auth = lastReq.userInfo.toString() + "@"
            referer = referer.replace(auth, "")
        }
        return referer
    }

    private func parserfile(req: Request): Request {
        var resq: Request = req
        resq.header.set("Content-Type","${types}; boundary=----WebKitFormBoundaryari0emH33oMihIU4")
        return resq
    }

    public func uploadFile(filepath: String,url: String): Unit {
        readable = true
        let files: (String,String) = isFilePathValid(filepath)
        types = MimeType.getMimeType(files[1])
        let condis: String = "form-data; name=\"file\"; filename=\"" + files[0] +"\"; "
        let fs: Array<Byte> = File.readFrom(filepath)
        filedata.write("------WebKitFormBoundaryari0emH33oMihIU4\r\n".toUtf8Array())
        filedata.write(("Content-Disposition: " + condis + "Content-Type: " + types+"\r\n\r\n").toUtf8Array())
        filedata.write(fs)
        filedata.write("\r\n".toUtf8Array())
        filedata.write("------WebKitFormBoundaryari0emH33oMihIU4--".toUtf8Array())
        this.filePost(url)
    }

    private func filePost(url: String): Unit {
        let body = ByteArrayStream()
        let req = Request(RequestMethod.POST, url, body)
        this.doRequest(req)
    }

    public func downloadFile(downloadpath: String,url: String): Unit {
        downloadable = true
        this.downloadpath = downloadpath
        this.filePost(url)
    }

    private func parsefile(req: Request): Request {
        var resq: Request = req
        let isFiles: (String,String) = isFilePathValid(downloadpath)
        let fileTypes: String = MimeType.getMimeType(isFiles[1])
        let contents: Option<String> = resq.header.get("Content-Type")
        match(contents) {
            case Some(v) =>
                resq.header.set("Content-Type","${v};"+" "+"filename=\"" + downloadpath + "\"")
            case None =>
                resq.header.set("Content-Type","${fileTypes}; filename=\"" + downloadpath + "\"")
        }
        return resq
    }

    private func creatFile(rep: H1Response): H1Response {
        var resp: H1Response = rep
        let bodys: String = String.fromUtf8(resp.body_.readToEnd())
        writeFile(bodys)
        resp.body_ = parsesyncData(bodys).clone()
        var allData: String = String.fromUtf8(resp.allData.readToEnd())
        let str: Int64 = allData.indexOf(bodys).getOrThrow()
        let headerData: String = allData.substring(0,str)
        let strs: Int64 = headerData.indexOf("content-length").getOrThrow()
        let lastIndex: Int64 = headerData.indexOf("\n",strs+1).getOrThrow()
        let contents: String = headerData.substring(strs,lastIndex-strs)
        let ssss = "content-Length: ${resp.body_.length}"
        allData = allData.replace(contents,ssss)
        resp.allData = parseData(allData).clone()
        return resp
    }

    private func parseData(data: String): ByteArrayStream {
        let strs: Int64 = data.indexOf("------WebKitFormBoundaryari0emH33oMihIU4").getOrThrow()
        let fileDatas: String = data.substring(0,strs)
        var bodyData: ByteArrayStream = ByteArrayStream()
        bodyData.write(fileDatas.toUtf8Array())
        return bodyData
    }

    private func parsesyncData(data: String): SyncByteArrayStream {
        let strs: Int64 = data.indexOf("------WebKitFormBoundaryari0emH33oMihIU4").getOrThrow()
        let fileDatas: String = data.substring(0,strs)
        var bodyData: SyncByteArrayStream = SyncByteArrayStream()
        bodyData.write(fileDatas.toUtf8Array())
        return bodyData
    }

    private func writeFile(str: String) {
        let strs: Int64 = str.indexOf("filename").getOrThrow()
        let fileIndex: Int64 = str.indexOf("\r\n",strs+1).getOrThrow()
        let secondIndex: Int64 = str.lastIndexOf("------WebKitFormBoundaryari0emH33oMihIU4--").getOrThrow()
        let fileData: String = str.substring(fileIndex+2,secondIndex-fileIndex-4)
        let strIndex: Int64 = str.indexOf('\"',strs+1).getOrThrow()
        let str2: Int64 = str.indexOf('\"',strIndex+1).getOrThrow()
        let filename: String = str.substring(strIndex+1, str2-strIndex-1)
        let path = getcwd()+"/"+filename
        let fs: File = File(path,CreateOrTruncate(false))
        if (fs.canWrite()) {
        	let readFile = fs.write(fileData.toUtf8Array())
        	fs.flush()
        	fs.close()
        } else {
            throw WriteException("Can not write file")
        }
    }

    private func checkResp(reqMethod: String, resp: H1Response, ireq: Request): (Bool, Bool, String) {
        var redirectMethod = reqMethod
        var shouldRedirect: Bool = true
        var includeBody: Bool = false
        var flag: Bool = true
        match (resp.statusCode) {
            case 301 | 302 | 303 =>
                if(reqMethod != "GET" && reqMethod != "HEAD") {
                    redirectMethod = "GET"
                }
            case 307 | 308 =>
                match (resp.header.get("Location")){
                    case Some(loc) =>
                        if ( loc.size > 0 ){
                            includeBody = true
                        }else{
                            flag = false
                        }
                    case None => flag = false
                }
            case _ => shouldRedirect = false
        }
        return (shouldRedirect, includeBody, redirectMethod)
    }

    private func canonicalAddr(url: URL): String {
        var ihost = url.hostName
        // TODO
        // if (parseIPv6(ihost)[1]) {
        //     ihost = "[" + url.hostname() + "]"
        // }
        let port = url.port
        if (port == "") {
            ihost = ihost + DEFAULT_PROTOCOL_PORT[url.scheme]
        }
        return ihost
    }

    private func isDomainOrSubdomain(sub: String, parent: String) {
        if (sub == parent) {
            return true
        }
        if (!sub.endsWith(parent)) {
            return false
        }
        return sub.endsWith("." + parent)
    }

    private func shouldCopyHeaderOnRedirect(hrKey :String, pre: URL, dest: URL){
        let chKey = HeaderDfaUtil.canonicalHeaderKey(hrKey)
        if (chKey == "Authorization" || chKey == "Www-Authenticate" || chKey == "Cookie" || chKey == "Cookie2") {
            var ihost = canonicalAddr(pre)
            var dhost = canonicalAddr(dest)
            return isDomainOrSubdomain(dhost, ihost)
        } else {
            return true
        }
    }

    private func copyHeader(src: Request, dst: Request, header: MimeHeader, cookies: HashMap<String, ArrayList<Cookie>>) {
        if (!cookies.isEmpty()) {
            var changed = false
            var dstResp = H1Response()
            let respCookies = dstResp.cookies()
            for (c in respCookies) {
                cookies.remove(c.name)
                changed = true
            }
            if (changed) {
                let ss = ArrayList<String>()
                for ((_, v) in cookies) {
                    for (vv in v) {
                        ss.append(vv.name + "=" + vv.value)
                    }
                }
                ss.sortBy({ a, b => a.compare(b)}, stable: true)
                header.set("Cookie", String.join(Array<String>(ss), delimiter: ";"))
            }
        }
        for ((k, vs) in header) {
            if (shouldCopyHeaderOnRedirect(k, src.url, dst.url)) {
                if (dst.method.toString().equals("GET") && k.equals("Content-Length")) {
                    continue
                }
                for (vv in vs) {
                    dst.header.set(k, vv)
                }
            }
        }
    }

    // private func stripPassword(u: URL): String {
    //     var passSet = u.user.password()
    //     match (passSet) {
    //         case Some(x) => u.toString().replace(u.user.toString(), u.user.username()+":***@")
    //         case None => u.toString()
    //     }
    // }

    /**
     * The Function is send
     *
     * @param req of Request
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func send(req: Request): H1Response {
        return this.doRequest(req)
    }

    /**
     * The Function is get
     *
     * @param url of String
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func get(url: String): H1Response {
        let req = Request(RequestMethod.GET, url.replace("0.0.0.0", "127.0.0.1"))
        return this.doRequest(req)
    }

    /**
     * The Function is head
     *
     * @param url of String
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func head(url: String): H1Response {
        let req = Request(RequestMethod.HEAD, url.replace("0.0.0.0", "127.0.0.1"))
        return this.doRequest(req)
    }

    /**
     * The Function is post
     *
     * @param url of String
     * @param contentType of String
     * @param body of ReadStream
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func post(url: String, contentType: String, body: InputStream): H1Response {
        let req = Request(RequestMethod.POST, url.replace("0.0.0.0", "127.0.0.1"), body)
        req.header.set("Content-Type", contentType)
        return this.doRequest(req)
    }

    /**
     * The Function is postForm
     *
     * @param url of String
     * @param data of Form
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    // public func postForm(url: String, data: Form): H1Response {
    //     var formData = data.encode()
    //     var input = ByteArrayStream()
    //     input.write(formData.toUtf8Array())
    //     let req = Request(RequestMethod.POST, url.replace("0.0.0.0", "127.0.0.1"), input)
    //     req.header.set("Content-Type", "application/x-www-form-urlencoded")
    //     return this.doRequest(req)
    // }

    public func postJson(url: String, json: JsonValue): H1Response{
        var jsonString = json.toString()
        var input = ByteArrayStream()
        input.write(jsonString.toUtf8Array())
        let req = Request(RequestMethod.POST, url.replace("0.0.0.0", "127.0.0.1"), input)
        req.header.set("Content-Type", "application/json; charset=UTF-8")
        return this.doRequest(req)
    }

    /**
     * The Function is put
     *
     * @param url of String
     * @param contentType of String.
     * @param body of ReadStream
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func put(url: String, contentType: String, body: InputStream): H1Response {
        let req = Request(RequestMethod.PUT, url.replace("0.0.0.0", "127.0.0.1"), body)
        req.header.set("Content-Type", contentType)
        return this.doRequest(req)
    }

    /**
     * The Function is putForm
     *
     * @param url of String
     * @param data of Form
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    // public func putForm(url: String, data: Form): H1Response {
    //     var formData = data.encode()
    //     var input = ByteArrayStream()
    //     input.write(formData.toUtf8Array())
    //     let req = Request(RequestMethod.PUT, url.replace("0.0.0.0", "127.0.0.1"), input)
    //     req.header.set("Content-Type", "application/x-www-form-urlencoded")
    //     return this.doRequest(req)
    // }

    // public func putJson(url: String, json: JsonValue): H1Response{
    //     var jsonString = json.toString()
    //     var input = ByteArrayStream()
    //     input.write(jsonString.toUtf8Array())
    //     let req = Request(RequestMethod.PUT, url.replace("0.0.0.0", "127.0.0.1"), input)
    //     req.header.set("Content-Type", "application/json; charset=UTF-8")
    //     return this.doRequest(req)
    // }

    /**
     * The Function is deleteForm
     *
     * @param url of String
     * @param data of Form
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    // public func deleteForm(url: String, data: Form): H1Response {
    //     var formData = data.encode()
    //     var input = ByteArrayStream()
    //     input.write(formData.toUtf8Array())
    //     let req = Request(RequestMethod.DELETE, url.replace("0.0.0.0", "127.0.0.1"), input)
    //     req.header.set("Content-Type", "application/x-www-form-urlencoded")
    //     return this.doRequest(req)
    // }

    // public func deleteJson(url: String, json: JsonValue): H1Response{
    //     var jsonString = json.toString()
    //     var input = ByteArrayStream()
    //     input.read(jsonString.toUtf8Array())
    //     let req = Request(RequestMethod.DELETE, url.replace("0.0.0.0", "127.0.0.1"), input)
    //     req.header.set("Content-Type", "application/json; charset=UTF-8")
    //     return this.doRequest(req)
    // }

    /**
     * The Function is delete
     *
     * @param url of String
     * @param contentType of String
     * @param body of ReadStream
     *
     * @return Type of Option<H1Response>
     * @since 0.29.3
     */
    public func delete(url: String, contentType: String, body: InputStream): H1Response {
        let req = Request(RequestMethod.DELETE, url.replace("0.0.0.0", "127.0.0.1") ,body)
        req.header.set("Content-Type", contentType)
        return this.doRequest(req)
    }

    public func suspend(): Unit {
        if (this.tlsEnabled()) {
            throw Exception("https client does not support suspension")
        }
        this.httpClientSuspend.store(true)
        synchronized(clientReaderListLock) {
            for (r in clientReaderList) {
                r.suspend()
            }
            clientReaderList.clear()
        }
    }

    // public func resume(): Unit {
    //     if (this.tlsEnabled()) {
    //         throw Exception("https client does not support suspension")
    //     }
    //     this.httpClientSuspend.store(false)
    //     this.startScheduledTask()
    // }

    public func isSuspended(): Bool {
        if (this.tlsEnabled()) {
            throw Exception("https client does not support suspension")
        }
        return this.httpClientSuspend.load()
    }

    public func tlsEnabled(): Bool {
        return match(this.tlsCfg) {
            case Some(v) => true
            case None => false
        }
    }

    // public open func startScheduledTask() {
    //     spawn {
    //         var sleepTime = TIMEOUT_100ms.nanoseconds()
    //         var allSleepTime = TIMEOUT_100ms.nanoseconds() * 100
    //         while (true) {
    //             var i: Int64 = 0
    //             while (i < allSleepTime) {
    //                 if (this.httpClientSuspend.load()) {
    //                     return
    //                 }
    //                 sleep(sleepTime)
    //                 i += sleepTime
    //             }
    //             synchronized(clientReaderListLock) {
    //                 if (!this.clientReaderList.isEmpty()) {
    //                     this.clientReaderList.removeIf({r: HttpReader => r.isClosed()})
    //                 }
    //             }
    //         }
    //     }
    // }

}

func defaultCheckRedirect(req: Request, reqs: ArrayList<Request>): Unit {
    if (reqs.size > 10) {
        throw Exception("stopped after 10 redirects")
    }
}