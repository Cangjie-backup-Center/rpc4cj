//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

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
