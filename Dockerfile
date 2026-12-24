FROM debian:trixie

ARG llmfit_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG LLMFIT_RELEASE
ARG LLMFIT_DEPENDS

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/llmfit
RUN mkdir -p /output/DEBIAN

COPY ${LLMFIT_RELEASE}/llmfit /output/usr/bin/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/llmfit/
COPY output/changelog.Debian /output/usr/share/doc/llmfit/
COPY output/README.md /output/usr/share/doc/llmfit/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/llmfit/changelog.Debian
RUN sed -i "s/llmfit_VERSION/$llmfit_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control
RUN sed -i "s/LLMFIT_DEPENDS/$LLMFIT_DEPENDS/" /output/DEBIAN/control
# The static musl builds have no dependencies: never ship an empty Depends.
RUN sed -i '/^Depends:[[:space:]]*$/d' /output/DEBIAN/control

# COPY keeps the host's file modes (a 002 umask leaks group-write): normalise.
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/llmfit /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /llmfit_${FULL_VERSION}.deb
