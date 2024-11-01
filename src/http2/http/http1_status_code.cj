/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.http2.http

let STATUS_TEXT = HashMap<UInt16,String>(
[
    (HttpStatusCode.STATUS_CONTINUE,    "Continue"),
    (HttpStatusCode.STATUS_SWITCHING_PROTOCOLS,    "Switch Protocols"),
    (HttpStatusCode.STATUS_PROCESSING,    "Processing"),
    (HttpStatusCode.STATUS_EARLY_HINTS,    "Early Hints"),

    (HttpStatusCode.STATUS_OK,    "Ok"),
    (HttpStatusCode.STATUS_CREATED,    "Create"),
    (HttpStatusCode.STATUS_ACCEPTED,    "Accepted"),
    (HttpStatusCode.STATUS_NON_AUTHORITATIVE_INFO,    "Non-Authoritiative Infomation"),
    (HttpStatusCode.STATUS_NO_CONTENT,    "No Content"),
    (HttpStatusCode.STATUS_RESET_CONTENT,    "Reset Content"),
    (HttpStatusCode.STATUS_PARTIAL_CONTENT,    "Partial Content"),
    (HttpStatusCode.STATUS_MULTI_STATUS,    "Multi Status"),
    (HttpStatusCode.STATUS_ALREADY_REPORTED,    "Already Reported"),
    (HttpStatusCode.STATUS_IM_USED,    "IM Used"),

    (HttpStatusCode.STATUS_MULTIPLE_CHOICES,    "Multiple Choices"),
    (HttpStatusCode.STATUS_MOVED_PERMANENTLY,    "Moved Permanebntly"),
    (HttpStatusCode.STATUS_FOUND,    "Found"),
    (HttpStatusCode.STATUS_SEE_OTHER,    "See other"),
    (HttpStatusCode.STATUS_NOT_MODIFIED,    "Not Modified"),
    (HttpStatusCode.STATUS_USE_PROXY,    "Use Proxy"),

    (HttpStatusCode.STATUS_TEMPORARY_REDIRECT,    "Temporary Redirect"),
    (HttpStatusCode.STATUS_PERMANENT_REDIRECT,    "Permanent Redirect"),

    (HttpStatusCode.STATUS_BAD_REQUEST,    "Bad Request"),
    (HttpStatusCode.STATUS_UNAUTHORIZED,    "Unauthorized"),
    (HttpStatusCode.STATUS_PAYMENT_REQUIRED,    "Payment Required"),
    (HttpStatusCode.STATUS_FORBIDDEN,    "Forbidden"),
    (HttpStatusCode.STATUS_NOT_FOUND,    "Not Found"),
    (HttpStatusCode.STATUS_METHOD_NOT_ALLOWED,    "Method Not Allowed"),
    (HttpStatusCode.STATUS_NOT_ACCEPTABLE,    "Not Acceptable"),
    (HttpStatusCode.STATUS_PROXY_AUTH_REQUIRED,    "Proxy Authentication Reqyired"),
    (HttpStatusCode.STATUS_REQUEST_TIMEOUT,    "Request Timeout"),
    (HttpStatusCode.STATUS_CONFLICT,    "Conflict"),
    (HttpStatusCode.STATUS_GONE,    "Gone"),
    (HttpStatusCode.STATUS_LENGTH_REQUIRED,    "Length Required"),
    (HttpStatusCode.STATUS_PRECONDITION_FAILED,    "Precondition Failed"),
    (HttpStatusCode.STATUS_REQUEST_URI_TOO_LONG,    "Request Uri Too Long"),
    (HttpStatusCode.STATUS_UNSUPPORTED_MEDIA_TYPE,    "Unsupported Media Type"),
    (HttpStatusCode.STATUS_REQUESTED_RANGE_NOT_SATISFIABLE,    "Requested Range Not Satisfiable"),
    (HttpStatusCode.STATUS_EXPECTATION_FAILED,    "Expectation Failed"),
    (HttpStatusCode.STATUS_TEAPOT,    "I'm a teapot"),
    (HttpStatusCode.STATUS_MISDIRECTED_REQUEST,    "Misdirected Request"),
    (HttpStatusCode.STATUS_UNPROCESSABLE_ENTITY,    "Unprocessable Entity"),
    (HttpStatusCode.STATUS_LOCKED,    "Locked"),
    (HttpStatusCode.STATUS_FAILED_DEPENDENCY,    "Failed Dependency"),
    (HttpStatusCode.STATUS_TOO_EARLY,    "Too Early"),
    (HttpStatusCode.STATUS_UPGRADE_REQUIRED,    "Upgrade Required"),
    (HttpStatusCode.STATUS_PRECONDITION_REQUIRED,    "Precondition Required"),
    (HttpStatusCode.STATUS_TOO_MANY_REQUESTS,    "Too Many Requests"),
    (HttpStatusCode.STATUS_REQUEST_HEADER_FIELDS_TOO_LARGE,    "Request Header Fields Too Large"),
    (HttpStatusCode.STATUS_UNAVAILABLE_FOR_LEGAL_REASONS,    "Unavatilable For Legal Reasons"),

    (HttpStatusCode.STATUS_INTERNAL_SERVER_ERROR,    "Internal Server Error"),
    (HttpStatusCode.STATUS_NOT_IMPLEMENTED,    "Not Iemplemented"),
    (HttpStatusCode.STATUS_BAD_GATEWAY,    "Bad Gateway"),
    (HttpStatusCode.STATUS_SERVICE_UNAVAILABLE,    "Service Unavailable"),
    (HttpStatusCode.STATUS_GATEWAY_TIMEOUT,    "Gateway Timeout"),
    (HttpStatusCode.STATUS_HTTP_VERSION_NOT_SUPPORTED,    "HTTP Version Not Supported"),
    (HttpStatusCode.STATUS_VARIANT_ALSO_NEGOTIATES,    "Variant Also Negotiates"),
    (HttpStatusCode.STATUS_INSUFFICIENT_STORAGE,    "Insufficient Storage"),
    (HttpStatusCode.STATUS_LOOP_DETECTED,    "Loop Detected"),
    (HttpStatusCode.STATUS_NOT_EXTENDED,    "Not Extended"),
    (HttpStatusCode.STATUS_NETWORK_AUTHENTICATION_REQUIRED,    "Network Authentication Required")
]
)