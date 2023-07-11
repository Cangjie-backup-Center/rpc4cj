/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file handle the resquset and handle the response class.
 */

package http2.utils


//  application/javascript:这个属性亲测在IE8以下的浏览器中无法被识别。
public class MimeType {
    public static func getMimeType(str: String): String {
        str
        return "application/octet-stream"
    }
}

public func isFilePathValid(filePath: String): (String,String) {
    let con: Option<Int64> = filePath.lastIndexOf("/")
    var lastSlash: Int64 = 0
    match (con) {
       case Some(v) => lastSlash = v
       case None => throw Exception("Invalid filepath")
    }
    // let directoryName: String = filePath.substring(0, lastSlash)
    let fileName: String = filePath.substring(lastSlash + 1)
    let confield: Option<Int64> = fileName.lastIndexOf(".")
    var len: Int64 = 0
    match (confield) {
       case Some(v) => len = v
       case None => throw Exception("Invalid filepath. Need to include filename")
    }
    let fields: String = fileName.substring(len+1)
    return (fileName,fields)
}
