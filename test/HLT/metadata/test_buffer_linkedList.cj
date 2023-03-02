//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf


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
public class GRPCServerTest {
	var returnTag:Int64 = 0

    @TestCase   
    func testGRPC():Unit{
		let itemList = ItemList<Int64>()
		itemList.append(120)
		itemList.append(12)
		itemList.prepend(110)
		// public func insert(index: Int64, element: T): Unit 
		itemList.insert(0,-64)
		// public func getFirst(): T
		var member_F:Int64 = itemList.getFirst()
		// println("member_F: >> ${member_F}")
		@Assert(member_F,-64)
		// public func peek(): T
		member_F = itemList.peek()
		@Assert(member_F,-64)

		// public func getLast(): T
		var member_end:Int64 = itemList.getLast()
		@Assert(member_end,12)

		// public func iterator(): Iterator<T>
		let it:Iterator<Int64> = itemList.iterator()
		var res:Int64 = 0
		for(i in 0..itemList.size){
			res += it.next().getOrThrow()
		}
		@Assert(res,178)

		// public func remove(index: Int64): T
		res = itemList.remove(1)
		@Assert(res,110)
		// public func removeFirst(): T 
		res = itemList.removeFirst()
		@Assert(res,-64)
		// public func removeLast(): T 
		res = itemList.removeLast()
		@Assert(res,12)
		// public func dequeueAll(): ?ItemNode<T>
		try{
			var ItemNode = itemList.dequeueAll().getOrThrow()
		}catch(e1:Exception){
			println("e1: >> ${e1.toString()}")
			returnTag = 1
		}
		@Assert(returnTag,0)
    }

}
