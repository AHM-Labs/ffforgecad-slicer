FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV ANDROID_NDK_VERSION=r27c
ENV ANDROID_NDK_HOME=/opt/android-ndk

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    ninja-build \
    git \
    curl \
    unzip \
    ca-certificates \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Install Android NDK r27c
RUN curl -fsSL "https://dl.google.com/android/repository/android-ndk-${ANDROID_NDK_VERSION}-linux.zip" -o /tmp/ndk.zip \
    && unzip -q /tmp/ndk.zip -d /opt \
    && mv "/opt/android-ndk-${ANDROID_NDK_VERSION}" "${ANDROID_NDK_HOME}" \
    && rm -f /tmp/ndk.zip

WORKDIR /build-cura

# Download Ultimaker/CuraEngine 4.13.1, stb (pinned commit from FindStb.cmake), RapidJSON, and Cura 4.13.1 definitions
RUN mkdir -p /build-cura/src /opt/stb_root /opt/rapidjson /out/definitions && \
    git clone --depth 1 --branch 4.13.1 https://github.com/Ultimaker/CuraEngine.git /build-cura/src/CuraEngine && \
    git clone https://github.com/nothings/stb.git /opt/stb_root/stb && \
    git -C /opt/stb_root/stb checkout d5d052c806eee2ca1f858cb58b2f062d9fa25b90 && \
    git clone --depth 1 --branch v1.1.0 https://github.com/Tencent/rapidjson.git /opt/rapidjson && \
    curl -fsSL https://raw.githubusercontent.com/Ultimaker/Cura/4.13.1/resources/definitions/fdmprinter.def.json -o /out/definitions/fdmprinter.def.json && \
    curl -fsSL https://raw.githubusercontent.com/Ultimaker/Cura/4.13.1/resources/definitions/fdmextruder.def.json -o /out/definitions/fdmextruder.def.json

# Cross-compile CuraEngine 4.13.1 for Android arm64-v8a (16KB page-aligned)
RUN sed -i 's/if (UNIX)/if (UNIX AND NOT ANDROID)/' /build-cura/src/CuraEngine/CMakeLists.txt && \
    cmake -G Ninja \
    -S /build-cura/src/CuraEngine \
    -B /build-cura/build \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK_HOME}/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=arm64-v8a \
    -DANDROID_PLATFORM=android-26 \
    -DANDROID_STL=c++_shared \
    -DENABLE_ARCUS=OFF \
    -DBUILD_TESTS=OFF \
    -DENABLE_OPENMP=OFF \
    -DStb_INCLUDE_DIRS=/opt/stb_root \
    -DCURA_ENGINE_VERSION=4.13.1 \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_EXE_LINKER_FLAGS="-Wl,-z,max-page-size=16384" && \
    cmake --build /build-cura/build --target CuraEngine -j"$(nproc)" && \
    "${ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" --strip-unneeded /build-cura/build/CuraEngine && \
    cp /build-cura/build/CuraEngine /out/libcuraengine_cli.so && \
    "${ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf" -d /out/libcuraengine_cli.so | grep NEEDED
