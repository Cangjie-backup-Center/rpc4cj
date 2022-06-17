<p align="center">
<img src="./doc/assets/logo.png" width="60%" >
</p>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.28.4-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-90%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>


## <img alt="" src="./doc/assets/readme-icon-introduction.png" style="display: inline-block;" width=3%/>介绍

一个高性能、开源和通用的 RPC 框架，基于ProtoBuf(Protocol Buffers) 序列化协议开发，且支持众多开发语言。面向服务端和移动端，基于 HTTP/2 设计，带来诸如双向流、流控、头部压缩、单 TCP 连接上的多复用请求等特。这些特性使得其在移动设备上表现更好，更省电和节省空间占用。

### 特性

- 🚀 grpc可以跨语言使用。支持多种语言 支持C++、Java、Go、Python、Ruby、C#、Node.js、Android Java、Objective-C、PHP等编程语言。

- 🚀 基于 IDL ( 接口定义语言（Interface Define Language）)文件定义服务，通过 proto3 工具生成指定语言的数据结构、服务端接口以及客户端 Stub。

- 💪 通信协议基于标准的 HTTP/2 设计，支持·双向流、消息头压缩、单 TCP 的多路复用、服务端推送等特性，这些特性使得 gRPC 在移动端设备上更加省电和节省网络流量。

- 🛠️ 序列化支持 PB（Protocol Buffer）和 JSON，PB 是一种语言无关的高性能序列化框架，基于 HTTP/2 + PB, 保障了 RPC 调用的高性能。

- 🌍 安装简单，扩展方便（用该框架每秒可达到百万个RPC）。

### 路线

<p align="center">
<img src="./doc/assets/milestone.png" width="100%" >
</p>



##    <img alt="" src="./doc/assets/readme-icon-framework.png" style="display: inline-block;" width=3%/> 软件架构

### 架构图

<p align="center">
<img src="./doc/assets/framework.jpg" width="60%" >
</p>

- gRPC使客户端和服务端应用程序可以透明地进行通信,并简 化了连接系统的构建。

### 源码目录

```shell
.
├── README.md
├── doc
│   ├── assets
│   ├── design.md
│   ├── proposal.md
│   └── xxx_lib.md
├── src
│   └── Template.cj
└── test
    ├── HLT
    ├── LLT
    └── UT
```

- `doc`是库的设计文档、提案、库的使用文档
- `src`是库源码目录
- `test`是存放测试用例，包括HLT用例、LLT 用例和UT用例

### 接口说明

主要是核心类和成员函数说明

#### class Server

##### func RegisterService

服务注册

```cangjie
public func RegisterService(desc: ServiceDesc，ss: Any): Unit
```

##### func Serve

服务调用

```cangjie
func Serve(lis：net.Listener): Unit
```

#### class Cilentconn

##### func WaitForStateChange

客户端等待，直到等到连接状态改变或超时

```cangjie
func WaitForStateChange(sourceState：connectivity.State): Unit
```

##### func waitForResolvedAddrs

解析服务器地址

```cangjie
func waitForResolvedAddrs(): Bool
```

#### class ClientTransport

##### func WriteHeader

向指定流发送标头元数据

```cangjie
func WriteHeader(s :Stream, md :metadata.MD): Bool
```

##### func WriteStatus

将流的状态发送到客户端

```cangjie
func WriteStatus(s ：Stream, st :status.Status): Bool
```

#### func xxxx

Top level函数功能描述

```cangjie
func xxxx(): Unit
```

## <img alt="" src="./doc/assets/readme-icon-compile.png" style="display: inline-block;" width=3%/>编译执行

### 编译

编译描述和具体shell命令

```shell
cpm update
cpm build
```

### xx示例

示例描述

```cangjie
import xxx.*

```

执行结果如下：

```shell
xxx
```



## <img alt="" src="./doc/assets/readme-icon-contribute.png" style="display: inline-block;" width=3%/>参与贡献

主要写参与贡献的人以及个人主页链接

[@chinesebear](https://gitee.com/chinesebear)[@chenshushen](https://gitee.com/chenshushen)[@Thanksyjj](https://gitee.com/Thanksyjj)

