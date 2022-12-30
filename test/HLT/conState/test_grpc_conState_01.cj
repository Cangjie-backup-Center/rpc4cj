//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from http2 import frame.*
from http2 import hpack.*
from http2 import buffer.*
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
