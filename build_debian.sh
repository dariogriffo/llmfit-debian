llmfit_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$llmfit_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <llmfit_version> <build_version> [architecture]"
    echo "Example: $0 1.1.27 1 arm64"
    echo "Example: $0 1.1.27 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, riscv64, all"
    exit 1
fi

# amd64 and arm64 use upstream's musl builds, which are fully static: no glibc
# floor, no dependencies, so they go into every suite. Upstream's x86_64 glibc
# build needs glibc 2.39 (not bookworm or jammy), so it is never used.
# riscv64 has no musl build: the glibc one needs glibc 2.27 and libgcc_s.
get_llmfit_release() {
    local arch=$1
    case "$arch" in
        "amd64")
            echo "llmfit-v${llmfit_VERSION}-x86_64-unknown-linux-musl"
            ;;
        "arm64")
            echo "llmfit-v${llmfit_VERSION}-aarch64-unknown-linux-musl"
            ;;
        "riscv64")
            echo "llmfit-v${llmfit_VERSION}-riscv64gc-unknown-linux-gnu"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Runtime dependencies per architecture (empty for the static musl builds).
get_llmfit_depends() {
    case "$1" in
        "riscv64")
            echo "libc6 (>= 2.27), libgcc-s1"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local llmfit_release
    local llmfit_depends

    llmfit_release=$(get_llmfit_release "$build_arch")
    if [ -z "$llmfit_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, riscv64"
        return 1
    fi
    llmfit_depends=$(get_llmfit_depends "$build_arch")

    echo "Building for architecture: $build_arch using $llmfit_release"

    # Clean up any previous builds for this architecture
    rm -rf "$llmfit_release" || true
    rm -f "${llmfit_release}.tar.gz" "${llmfit_release}.tar.gz.sha256" || true

    # Download the binary and upstream's checksum for it
    local base="https://github.com/AlexsJones/llmfit/releases/download/v${llmfit_VERSION}"
    if ! wget -q "${base}/${llmfit_release}.tar.gz" \
        || ! wget -q "${base}/${llmfit_release}.tar.gz.sha256"; then
        echo "❌ Failed to download llmfit binary for $build_arch"
        return 1
    fi

    if ! sha256sum -c "${llmfit_release}.tar.gz.sha256"; then
        echo "❌ Checksum mismatch for ${llmfit_release}.tar.gz"
        return 1
    fi
    rm -f "${llmfit_release}.tar.gz.sha256"

    # The tarball holds one directory named after the release:
    # <release>/{llmfit,LICENSE,README.md}
    if ! tar -xf "${llmfit_release}.tar.gz"; then
        echo "❌ Failed to extract llmfit binary for $build_arch"
        return 1
    fi

    rm -f "${llmfit_release}.tar.gz"

    if [ ! -f "$llmfit_release/llmfit" ]; then
        echo "❌ Unexpected tarball layout: $llmfit_release/llmfit not found"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$llmfit_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "llmfit-$build_arch" \
        --build-arg llmfit_VERSION="$llmfit_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg LLMFIT_RELEASE="$llmfit_release" \
        --build-arg LLMFIT_DEPENDS="$llmfit_depends"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "llmfit-$build_arch")"
    if ! docker cp "$id:/llmfit_$FULL_VERSION.deb" - > "./llmfit_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" > /dev/null || true

    if ! tar -xf "./llmfit_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$llmfit_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building llmfit $llmfit_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures (upstream's Linux builds: x86_64, aarch64, riscv64gc)
    ARCHITECTURES=("amd64" "arm64" "riscv64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la llmfit_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
