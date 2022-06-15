package grpc

public class ClientConn {
	private var target: String               // User's dial target.
	// private var parsedTarget: resolver.Target      // See parseTargetAndFindResolver().
	// private var authority: string               // See determineAuthority().
	// private var dopts: dialOptions          // Default and user specified dial options.
	// private var channelzID: channelz.Identifier // Channelz identifier for the channel.

    init(target: String) {
		this.target = target
	}

    public func invoke(method: String, input: Any): Any {
	    var cs = ClientStream(this, method)
	    cs.sendMsg(input)
		return cs.recvMsg()
    }
	    
}

public func dial(target: String): ClientConn {
		return dialContext(target)
}

func dialContext(target: String): ClientConn {
	var cc: ClientConn= ClientConn(target)
		// csMgr:             &connectivityStateManager{},
		// conns:             make(map[*addrConn]struct{}),
		// dopts:             defaultDialOptions(),
		// blockingpicker:    newPickerWrapper(),
		// czData:            new(channelzData),
		// firstResolveEvent: grpcsync.NewEvent(),
	return cc
}