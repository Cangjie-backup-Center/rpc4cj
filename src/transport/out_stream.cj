
package transport

let EMPTY_OUTSTREAM: OutStream = OutStream(isNone: true)

class OutStream {
    protected var id: UInt32 = 0
    protected var state: Int64 = 0
    protected var itl: ItemList<Any> = ItemList<Any>()
    protected var bytesOutStanding: Int64 = 0
    protected var wq: WriteQuota = NULL_WRITEQUOTA

    static let OUTSTREAM_EMPTY: OutStream = OutStream(isNone: true)

    protected var next: ?OutStream
    protected var prev: ?OutStream

    protected var isNone: Bool = false

    init(id!: UInt32 = 0, state!: Int64 = 0, itl!: ItemList<Any> = ItemList<Any>(),
            bytesOutStanding!: Int64 = 0, wq!: WriteQuota = NULL_WRITEQUOTA,
            next!: ?OutStream = None,
            prev!: ?OutStream = None,
            isNone!: Bool = false){
        this.id = id
        this.state = state
        this.itl = itl
        this.bytesOutStanding = bytesOutStanding
        this.wq = wq
        this.next = next
        this.prev = prev
        this.isNone = isNone
    }

    public func toString(): String {
        return "id = ${id}, state = ${state}, itl.size = ${itl.size}, bytesOutStanding = ${bytesOutStanding}"
    }

    public func isNull(): Bool {
        return this.isNone
    }

    func deleteSelf(): Unit {
    	match(this.prev){
    	    case Some(v) => this.prev.getOrThrow().next = this.next
    	    case None => ()
    	}
        match(this.next){
            case Some(v) => this.next.getOrThrow().prev = this.prev
            case None => ()
        }

    	this.next = OUTSTREAM_EMPTY
    	this.prev = OUTSTREAM_EMPTY
    }
}

class OutStreamList {

    /*
     * The following are sentinel objects that mark the beginning and end of the list.
     * They do not contain any item lists. All valid objects are inserted between them.
     * This is necessary, so that an outStream object can delete self () in O (1) time without knowing which list it belongs to.
     */
    protected var head: OutStream
    protected var tail: OutStream

    protected var headNextIsTail: Bool = false
    protected var tailPrevIsHead: Bool = false

    init(head!: OutStream = EMPTY_OUTSTREAM, tail!: OutStream = EMPTY_OUTSTREAM){
        this.head = head
        this.tail = tail
    }

    static func newOutStreamList(): OutStreamList {
        var head: OutStream = EMPTY_OUTSTREAM
        var tail: OutStream = EMPTY_OUTSTREAM
        head.next = tail
        tail.prev = head
        return OutStreamList(
            head: head,
            tail: tail
        )
    }

    func enqueue(s: OutStream): Unit {
    	var e: ?OutStream = this.tail.prev

    	match(e){
            case Some(e2) => e2.next = s
            case None => ()
        }

    	s.prev = e

    	s.next = this.tail
    	this.tail.prev = s
    }

    //Remove from the beginning of the list.
    func dequeue(): OutStream {
    	let os: ?OutStream = this.head.next
    	match(os){
            case Some(os2) =>
                    if(refEq(os2, this.tail)) {
                    	return EMPTY_OUTSTREAM
                    }
                    os2.deleteSelf()
                    return os2
            case None => return OutStream(isNone: true)
        }
    }
}

