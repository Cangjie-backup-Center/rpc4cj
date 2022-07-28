### grpc 接口说明

主要是核心类和成员函数说明

#### class ClientConn

```
public func invoke(method: String, input: Any, output: Any): Unit
public func getTarget(): String
public func close()
public func connect()
public func getState(): ConState
public func newAddrConn(addr: String): Unit
public func WaitForStateChange(sourceState: ConState): Bool
public func GetMethodConfig(method: String): MethodConfig
```

#### func dial

```
public func dial(target: String): ClientConn
```

#### func DialOption

```
public func newFuncDialOption(f: (DialOptions) -> Unit ): FuncDialOption
public func newFuncDialOption(f: (DialOptions) -> Unit ): FuncDialOption
public func failOnNonTempDialError(bol: Bool): DialOption
public func withAuthority(str: String): DialOption
public func withBackoffConfig(b: BackoffConfig): DialOption
public func withBackoff(bs: Strategy): DialOption
public func withReadBufferSize(s: Int64): DialOption
public func withInitialWindowSize(s: Int32): DialOption
public func withInitialConnWindowSize(s: Int32): DialOption
public func withMaxMsgSize(s: Int64): DialOption
public func withCodec(c: BaseCodec): DialOption
```

#### class FuncDialOption

```
public func apply(dos: DialOptions)
```

#### class Proto

```
public static func marshal(m: MessageLite): ArrayList<Byte>
```

#### enum ConState

```
    |IDLE
    |CONNECTING
    |READY
    |TRANSIENT_FAILURE
    |SHUTDOWN
    |INVALID_STATE
public operator func == (that: ConState): Bool
public operator func != (that: ConState): Bool
```