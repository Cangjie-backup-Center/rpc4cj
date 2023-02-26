
git checkout windows_20230223

cd ..

git clone -b lib_grpc https://gitee.com/HW-PLLab/ci_lib.git third --depth 1
mkdir lib protobuf
cd protobuf
mkdir json
cd ..
xcopy /y .\third\windows\lib\lib_grpc\* .\lib
xcopy /y .\third\windows\lib\lib_grpc\protobuf\* .\protobuf\
xcopy /y .\third\windows\lib\lib_grpc\protobuf\json\* .\protobuf\json\

git clone https://gitee.com/HW-PLLab/http2.git
cd http2
cpm build
cd ..

md ci_lib
cd ci_lib
mkdir http2 json cryptocj
cd ..
xcopy /y .\http2\build\http2\ .\ci_lib\http2

git clone https://gitee.com/HW-PLLab/json.git
cd json
git checkout v0.0.1.B002
cpm build
cd ..
xcopy /y .\json\build\json\ .\ci_lib\json

xcopy /y .\cryptocj\build\cryptocj\ .\ci_lib\cryptocj

cpm build