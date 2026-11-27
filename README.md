# CMS
Content management server project written in C++ with MongoDB

<p>
  <img src="https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fgithub.com%2Frandop%2Fcms%2Fraw%2Frefs%2Fheads%2Fmaster%2FVERSION&search=(.*)&label=Version" />
  <img src="https://img.shields.io/badge/STD-C%2B%2B20-white.svg?cacheSeconds=2592000" />
  <a href="https://github.com/randop/cms">
    <img alt="Maintenance" src="https://img.shields.io/badge/Maintained%3F-yes-green.svg" target="_blank" />
  </a>
  <img src="https://img.shields.io/badge/Conventional%20Commits-1.0.0-%23FE5196?logo=conventionalcommits&logoColor=white" />
</p>

>  Copyright © 2010 — 2026 Randolph Ledesma
>
> Licensed under the Apache License, Version 2.0 (the "License");
> you may not use this file except in compliance with the License.
> You may obtain a copy of the License at
>
>    http://www.apache.org/licenses/LICENSE-2.0
>
> Unless required by applicable law or agreed to in writing, software
> distributed under the License is distributed on an "AS IS" BASIS,
> WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
> See the License for the specific language governing permissions and
> limitations under the License.
>

Originated from [https://gitlab.com/randop/applications/](https://gitlab.com/randop/applications/)

## Dependencies
1. `libmongoc` and `libbson`
```bash
MONGODBCDRIVER_VERSION="2.5.10"
MONGODBC_DIR=$HOME/opt/mongo-c-driver
MONGODBCDRIVER_DIR=$MONGODBC_DIR/$MONGODBCDRIVER_VERSION
mkdir -p $MONGODBC_DIR/current
git clone -b ${MONGODBCDRIVER_VERSION} --depth 1 https://github.com/mongodb/mongo-c-driver.git $MONGODBCDRIVER_DIR
mkdir -p $MONGODBCDRIVER_DIR/build 
cd $MONGODBCDRIVER_DIR/build && cmake .. -DCMAKE_INSTALL_PREFIX=$MONGODBC_DIR/current
cd $MONGODBCDRIVER_DIR/build && make install
LOCAL_PKGLIB=$HOME/.local/lib/pkgconfig
mkdir -pv $LOCAL_PKGLIB
rm -fv $LOCAL_PKGLIB/mongoc.pc $LOCAL_PKGLIB/bson.pc
rm -fv $LOCAL_PKGLIB/mongoc-static.pc $LOCAL_PKGLIB/bson-static.pc
rm -fv $LOCAL_PKGLIB/mongoc2.pc $LOCAL_PKGLIB/bson2.pc
rm -fv $LOCAL_PKGLIB/mongoc2-static.pc $LOCAL_PKGLIB/bson2-static.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/mongoc2.pc $LOCAL_PKGLIB/mongoc.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/mongoc2.pc $LOCAL_PKGLIB/mongoc2.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/mongoc2-static.pc $LOCAL_PKGLIB/mongoc2-static.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/bson2.pc $LOCAL_PKGLIB/bson.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/bson2.pc $LOCAL_PKGLIB/bson2.pc
ln -sv $MONGODBC_DIR/current/lib/pkgconfig/bson2-static.pc $LOCAL_PKGLIB/bson2-static.pc

MONGODBCPPDRIVER_VERSION="4.6.2"
export CMAKE_PREFIX_PATH="$MONGODBC_DIR/current/lib/cmake:$CMAKE_PREFIX_PATH"
MONGODBCPP_DIR="$HOME/opt/mongo-cpp-driver"
MONGODBCPP_CURRENT="${MONGODBCPP_DIR}/current"
MONGODBCPP_VERSION_DIR="${MONGODBCPP_DIR}/${MONGODBCPPDRIVER_VERSION}"
MONGODBCPP_BUILD_DIR="${MONGODBCPP_DIR}/${MONGODBCPPDRIVER_VERSION}/build"
rm -rf $MONGODBCPP_CURRENT
mkdir -p $MONGODBCPP_CURRENT
git clone \
  -b "r${MONGODBCPPDRIVER_VERSION}" \
  --depth 1 https://github.com/mongodb/mongo-cxx-driver.git ${MONGODBCPP_VERSION_DIR}

echo 'set(NEED_DOWNLOAD_C_DRIVER false CACHE INTERNAL "")' >"${MONGODBCPP_VERSION_DIR}/cmake/FetchMongoC.cmake"
mkdir -p ${MONGODBCPP_BUILD_DIR}
cd $MONGODBCPP_BUILD_DIR
cmake .. -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=$MONGODBCPP_CURRENT \
  -DENABLE_TESTS=OFF \
  -DENABLE_EXAMPLES=OFF \
  -DENABLE_UNINSTALL=OFF \
  -DBUILD_SHARED_LIBS=OFF \
  -DBUILD_SHARED_AND_STATIC_LIBS=OFF \
  -DNEED_DOWNLOAD_C_DRIVER=OFF \
  -DCMAKE_CXX_FLAGS="-Wno-deprecated-declarations"
make -j$(nproc) && make install
rm -fv $LOCAL_PKGLIB/libbsoncxx1-static.pc $LOCAL_PKGLIB/libmongocxx1-static.pc
ln -sv "$MONGODBCPP_CURRENT/lib/pkgconfig/libbsoncxx1-static.pc" $LOCAL_PKGLIB/libbsoncxx1-static.pc
ln -sv "$MONGODBCPP_CURRENT/lib/pkgconfig/libmongocxx1-static.pc" $LOCAL_PKGLIB/libmongocxx1-static.pc
```

## Development
1. Boot the development mongo database
```bash
docker compose up --renew-anon-volumes
```
2. Configure the Build
```bash
export LD_LIBRARY_PATH=/usr/local/lib:/opt/boost/current/lib:$HOME/opt/mongo-c-driver/current/lib:$HOME/opt/mongo-cpp-driver/current/lib
export PKG_CONFIG_PATH="$HOME/.local/lib/pkgconfig:$PKG_CONFIG_PATH"
export CMAKE_PREFIX_PATH="$HOME/opt/mongo-c-driver/current/lib/cmake:$HOME/opt/mongo-cpp-driver/current/lib/cmake:$CMAKE_PREFIX_PATH"
meson setup build --prefer-static --default-library=static
```
3. Compile
```bash
meson compile -C build
```

## Build and Deploy
```bash
docker buildx create --name multiarch --use
docker buildx build --platform linux/amd64,linux/arm64 -t rfledesma/cms:latest --push .
```

Copyright © 2010 — 2026 [Randolph Ledesma](https://github.com/randop).

Last updated on 2026-11-27T01:42:21.000Z UTC