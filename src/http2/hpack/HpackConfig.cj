/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the HpkConf class.
 */

package http2.hpack

/**
 * The class is HpkConf
 * @author liyanqing14
 * @since 0.29.3
 */
public class HpkConf {
    /* 128 */
    protected static let CONST_128_I64: Int64 = 0x80
    /* 128 */
    protected static let CONST_128_U8: UInt8 = 0x80
    /* 127 */
    protected static let CONST_127_I64: Int64 = 0x7f
    /* 127 */
    protected static let CONST_127_U8: UInt8 = 0x7f
    /* 64 */
    protected static let CONST_64_U8: UInt8 = 0x40
    /* 63 */
    protected static let CONST_63_I64: Int64 = 0x3f
    /* 61 */
    protected static let STATIC_TABLE_SIZE: Int64 = 61
    /* 32 */
    protected static let CONST_32_I64: Int64 = 0x20
    /* 32 */
    protected static let CONST_32_U8: UInt8 = 0x20
    /* 31 */
    protected static let CONST_31_I64: Int64 = 0x1f
    /* 16 */
    protected static let CONST_16_U8: UInt8 = 0x10
    /* 8 */
    protected static let BYTE_SIZE: Int64 = 0x8
    /* 7 */
    protected static let INDEXD_SUCCESS: Int64 = 0x7
    /* 7 valid bit */
    protected static let VAILD_BIT : Int64 = 0x7
    /* 6 */
    protected static let INDEXD_TRUE: Int64 = 0x6
    /* 5 */
    protected static let CHANGE_TABLE: Int64 = 0x5
    /* 4 */
    protected static let INDEXD_NONE: Int64 = 0x4
    /* 4 */
    protected static let INDEXD_NEVER: Int64 = 0x4
}