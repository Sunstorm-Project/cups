PKG_CODE="SSTcups"
# CUPS 2.4.x is the OpenPrinting LTS line.  Picked over the
# Solaris-7-era 1.1.23 because we want IPP-Everywhere / driverless
# printing to current network printers (HP, Brother, Canon, etc.)
# and modern TLS for AirPrint queues.  The Solaris bits are still
# maintained — CUPS continues to build cleanly on illumos forks.
#
# Build is configured client-heavy but we still ship cupsd: a
# single workstation may want to attach a parallel/USB printer
# via the SS-4's parallel port through PPP/network later, and the
# server cost is small.  Optional deps (avahi/dbus/colord/pam/
# libpaper) are disabled to keep the closure flat — none of them
# have SST packages, and CUPS runs fine without.
VERSION="2.4.19"
URL="https://github.com/OpenPrinting/cups/releases/download/v${VERSION}/cups-${VERSION}-source.tar.gz"
SHA256="820984b12a67f98705785aae2dd1347fe0ac097828001d4583ff64574aed6389"

build_cups() {
    banner "Building: cups ${VERSION}"
    local staging_destination="${STAGING}/cups"
    local source_directory="${WORK}/cups-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    ensure_deps cups

    download "${URL}" "${SOURCES}/cups-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/cups-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/cups-${VERSION}.tar.gz"

    # CUPS's configure runs cross-compile-time tests for some libc
    # quirks. Pre-answer the ones that fail under cross because the
    # AC_TRY_RUN can't execute SPARC binaries on the Linux build host.
    cat > "${source_directory}/config.cache" << 'CACHE'
ac_cv_func_strlcpy=yes
ac_cv_func_strlcat=yes
ac_cv_func_getifaddrs=yes
ac_cv_func_poll=yes
CACHE

    # CUPS doesn't accept --with-sysroot, and it has its own option
    # style (mix of --enable / --disable / --with).  Disable the
    # optional integrations we don't have, force OpenSSL for TLS,
    # and skip docs to keep build time down.
    std_cross_build cups "${source_directory}" "$staging_destination" \
        --cache-file="${source_directory}/config.cache" \
        --disable-avahi \
        --disable-dbus \
        --disable-pam \
        --disable-libusb \
        --disable-acl \
        --disable-systemd \
        --disable-launchd \
        --without-libpaper \
        --without-perl \
        --without-php \
        --without-python \
        --without-java \
        --with-tls=openssl \
        --with-cups-user=daemon \
        --with-cups-group=daemon

    # Stage libcups + libcupsimage + headers + pkg-config files for
    # downstream consumers (gtk+2 for GtkPrintOperation, abiword,
    # gnumeric).
    cp -rP "${staging_destination}${PREFIX}/lib"/libcups*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -rP "${staging_destination}${PREFIX}/lib"/libcups*.a   "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include/cups"     "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/cups*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    # cups-config is the legacy way GTK+ 2's configure detects CUPS.
    # Stage it on PATH so gtk+2's --enable-cups can find it.
    if [ -f "${staging_destination}${PREFIX}/bin/cups-config" ]; then
        mkdir -p "${SYSROOT}${PREFIX}/bin"
        cp "${staging_destination}${PREFIX}/bin/cups-config" \
           "${SYSROOT}${PREFIX}/bin/" 2>/dev/null || true
    fi

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/cups"
}
