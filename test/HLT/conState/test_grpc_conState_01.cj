//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*

@Test
public class ClientConnTest {

    @TestCase
    func testEqual01():Unit{
        @Assert((ConState.SHUTDOWN==ConState.SHUTDOWN),true)
		@Assert((ConState.CONNECTING==ConState.CONNECTING),true)
		@Assert((ConState.READY==ConState.READY),true)
		@Assert((ConState.TRANSIENT_FAILURE==ConState.TRANSIENT_FAILURE),true)
		@Assert((ConState.IDLE==ConState.IDLE),true)
		@Assert((ConState.INVALID_STATE==ConState.INVALID_STATE),true)
        @Assert((ConState.SHUTDOWN==ConState.CONNECTING),false)
		@Assert((ConState.CONNECTING==ConState.READY),false)
		@Assert((ConState.READY==ConState.TRANSIENT_FAILURE),false)
		@Assert((ConState.TRANSIENT_FAILURE==ConState.IDLE),false)
		@Assert((ConState.IDLE==ConState.INVALID_STATE),false)
		@Assert((ConState.INVALID_STATE==ConState.SHUTDOWN),false)
    }
    @TestCase
    func testNotEqual01():Unit{
        @Assert((ConState.SHUTDOWN!=ConState.SHUTDOWN),false)
		@Assert((ConState.CONNECTING!=ConState.CONNECTING),false)
		@Assert((ConState.READY!=ConState.READY),false)
		@Assert((ConState.TRANSIENT_FAILURE!=ConState.TRANSIENT_FAILURE),false)
		@Assert((ConState.IDLE!=ConState.IDLE),false)
		@Assert((ConState.INVALID_STATE!=ConState.INVALID_STATE),false)
        @Assert((ConState.SHUTDOWN!=ConState.CONNECTING),true)
		@Assert((ConState.CONNECTING!=ConState.READY),true)
		@Assert((ConState.READY!=ConState.TRANSIENT_FAILURE),true)
		@Assert((ConState.TRANSIENT_FAILURE!=ConState.IDLE),true)
		@Assert((ConState.IDLE!=ConState.INVALID_STATE),true)
		@Assert((ConState.INVALID_STATE!=ConState.SHUTDOWN),true)
    }
}
