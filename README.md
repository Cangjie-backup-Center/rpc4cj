<div align="center">
<h1>GRPC</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.5-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.35.6-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-85.0%25-brightgreen" style="display: inline-block;" />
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
│   ├── cjcov
│   ├── api.md
│   ├── design.md
│   ├── proposal.md
│   └── xxx_lib.md
├── protobuf
├── src
│   └── attributes
│   └── buffer
│   └── exceptions
│   └── grpc
│   └── internal
│   └── net
│   └── resolver
│       └── dns
│       └── manual
│       └── passthrough
│   └── transport
│   └── util     
└── test
    ├── HLT
    ├── LLT
    └── UT
```

- `doc`是库的设计文档、提案、库的使用文档、LLT 用例覆盖报告
- `protobuf`是存放所依赖的protobuf静态库
- `src`是库源码目录
- `test`是存放测试用例，包括HLT用例、LLT 用例和UT用例

### 接口说明

主要是核心类和成员函数说明，详情见 [API](./doc/api.md)

## <img alt="" src="./doc/assets/readme-icon-compile.png" style="display: inline-block;" width=3%/> 编译执行

### 编译

编译描述和具体 shell 命令

```shell
git clone https://gitee.com/HW-PLLab/grpc.git;
git clone https://gitee.com/HW-PLLab/testJekins.git;
cd grpc;
cp -r ../testJekins/src/ci_test .;
python3 ci_test/main.py build;
```

### 示例

示例描述

运行任意一版本语言的 helloworld server example
可于 [Supported languages | gRPC ](https://grpc.io/docs/languages/) 内获取
安装 protobuf 软件:
ubuntu 系统可使用以下命令安装
...shell
apt install -y protobuf-compiler
protoc --version # 正确显示版本号即成功
...

示例proto文件：

```proto
syntax = "proto3";

option go_package = "google.golang.org/grpc/examples/helloworld/helloworld";
option java_multiple_files = true;
option java_package = "io.grpc.examples.helloworld";
option java_outer_classname = "HelloWorldProto";

package helloworld;

service Greeter {
  rpc SayHello (HelloRequest) returns (HelloReply) {}
}

message HelloRequest {
  string name = 1;
}

message HelloReply {
  string message = 1;
}
```
安装 protobuf-cj 插件，使用以下命令安装仓内插件 protobuf/protoc-gen-cj
```shell
chmod +x protobuf/protoc-gen-cj
cp -a protobuf/protoc-gen-cj /usr/local/bin
```

使用 protobuf-cj 用该 proto 文件生成 helloworld_pb.cj 文件, 放入test/LLT中，可以使用以下命令，参考 [README.md · PLLab/protobuf-cj - 码云 - 开源中国 (gitee.com)](https://gitee.com/HW-PLLab/protobuf-cj/blob/dev_develop/README.md)

```shell
protoc --cj_out=.  --proto_path=. $(proto_files) #--cj_out= 指定输出地址，--proto_path=指定proto文件路径
```

示例代码

使用测试框架运行，将 “xxxx" 处替换为本地代码仓库地址，并将源代码文件放入test/LLT中。

```cangjie
// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj -l grpc-cj
// EXEC: ./main

from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*
from protobuf import grpc.*
from std import time.*

var port: UInt16 = 50051
main (){
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp}")
}

```

启动仓内提供测试用 go 版本服务器

```shell
./test/LLT/test_grpc_post/go_server
```

另开一终端执行命令

```shell
python3 ci_test/main.py test
```

执行结果如下

```shell
result: {message: "Hello World"}
```

## <img alt="" src="./doc/assets/readme-icon-contribute.png" style="display: inline-block;" width=3%/>参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。

