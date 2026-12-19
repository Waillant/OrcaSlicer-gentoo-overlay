# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CMAKE_BUILD_TYPE=Release
CMAKE_MAKEFILE_GENERATOR=ninja

inherit cmake desktop flag-o-matic git-r3 multiprocessing xdg

DESCRIPTION="G-code generator for 3D printers (Bambu, Prusa, Voron, Creality and others)"
HOMEPAGE="https://www.orcaslicer.com/ https://github.com/OrcaSlicer/OrcaSlicer"

# The deps build and the Gentoo-specific options of this ebuild live on this branch until they are
# merged upstream. Override with EGIT_OVERRIDE_REPO_* / EGIT_OVERRIDE_BRANCH_* in the environment.
EGIT_REPO_URI="https://github.com/Waillant/OrcaSlicer.git"
EGIT_BRANCH="gentoo-ebuild"

# Dependencies taken from Gentoo instead of being built by deps/: the names DEP_SYSTEM_PACKAGES
# accepts. Everything else in deps/ is built into a private prefix and shipped in /opt/orcaslicer,
# because Gentoo lacks the version OrcaSlicer needs (Eigen 5, OCCT 8, FFmpeg 7, Python 3.12, the
# wxWidgets fork) or because the bundled Python and libdatachannel link the bundled OpenSSL/curl.
ORCA_SYSTEM_DEPS="Boost;TBB;ZLIB;PNG;JPEG;EXPAT;GMP;MPFR"

# Source archives of the bundled dependencies, as "<deps/ recipe folder> <URL>". These are the URLs
# and versions of deps/*/*.cmake: keep them in step. The deps build finds each archive by its own
# file name in DEP_DOWNLOAD_DIR/<folder>/ and checks its SHA256, so only DISTDIR names change.
ORCA_DEP_ARCHIVES=(
	"Eigen https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.zip"
	"Cereal https://github.com/USCiLab/cereal/archive/refs/tags/v1.3.0.zip"
	"Qhull https://github.com/qhull/qhull/archive/v8.0.2.zip"
	"GLFW https://github.com/glfw/glfw/archive/refs/tags/3.4.zip"
	"SLVS https://github.com/JacobStoren/SolveSpaceLib/archive/4d8704523e4bf212fadf5189f92484244f670fea.zip"
	"CGAL https://github.com/CGAL/cgal/releases/download/v6.2.1/CGAL-6.2.1.zip"
	"NLopt https://github.com/stevengj/nlopt/archive/v2.5.0.tar.gz"
	"libnoise https://github.com/SoftFever/Orca-deps-libnoise/archive/refs/tags/1.0.zip"
	"Draco https://github.com/google/draco/archive/refs/tags/1.5.7.zip"
	"Assimp https://github.com/assimp/assimp/archive/refs/tags/v5.4.3.tar.gz"
	"OpenSSL https://github.com/openssl/openssl/releases/download/openssl-3.5.9/openssl-3.5.9.tar.gz"
	"CURL https://github.com/curl/curl/archive/refs/tags/curl-8_23_0.zip"
	"OCCT https://github.com/Open-Cascade-SAS/OCCT/archive/refs/tags/V8_0_1.zip"
	"OpenCV https://github.com/opencv/opencv/archive/refs/tags/4.14.0.tar.gz"
	"python3 https://www.python.org/ftp/python/3.12.13/Python-3.12.13.tar.xz"
	"wxInspector https://github.com/Noisyfox/wxInspector/archive/refs/tags/v1.0.0.zip"
	"FFMPEG https://github.com/FFmpeg/FFmpeg/archive/refs/tags/n7.0.3.tar.gz"
	"AsyncMqtt https://github.com/redboltz/async_mqtt/archive/refs/tags/10.3.1.tar.gz"
)

# Dependencies the deps build clones with git: their GitHub archives lack the submodules they need.
ORCA_WX_REPO="https://github.com/OrcaSlicer/Orca-deps-wxWidgets.git"
ORCA_WX_COMMIT="89844cb1f80b17a5916d5274cd88317cac3e2a3c"
ORCA_DATACHANNEL_REPO="https://github.com/paullouisageneau/libdatachannel.git"
ORCA_DATACHANNEL_COMMIT="443f6934d9007eb7076ab7825ba330f355fcbead" # v0.24.5

# The uv binary the plugin manager installs Python packages with (ORCA_UV_VERSION in CMakeLists.txt).
ORCA_UV_VERSION="0.13.7"

orca_dep_distfile() {
	local folder=${1} url=${2}
	echo "${PN}-dep-${folder}-${url##*/}"
}

SRC_URI="
	amd64? ( https://github.com/astral-sh/uv/releases/download/${ORCA_UV_VERSION}/uv-x86_64-unknown-linux-gnu.tar.gz -> ${PN}-uv-${ORCA_UV_VERSION}-x86_64.tar.gz )
	arm64? ( https://github.com/astral-sh/uv/releases/download/${ORCA_UV_VERSION}/uv-aarch64-unknown-linux-gnu.tar.gz -> ${PN}-uv-${ORCA_UV_VERSION}-aarch64.tar.gz )
"
for _orca_dep in "${ORCA_DEP_ARCHIVES[@]}"; do
	SRC_URI+=" ${_orca_dep#* } -> $(orca_dep_distfile ${_orca_dep})"
done
unset _orca_dep

# OrcaSlicer is AGPL-3; the rest covers the dependencies shipped in /opt/orcaslicer.
LICENSE="AGPL-3 Apache-2.0 BSD BSD-2 GPL-3+ LGPL-2.1 LGPL-2.1+ LGPL-3+ MIT MPL-2.0 PSF-2 ZLIB curl openssl wxWinLL-3.1"
SLOT="0"
# Live ebuild: no keywords.
RESTRICT="test"

COMMON_DEPEND="
	>=dev-libs/boost-1.83:=[nls]
	>=dev-cpp/tbb-2021.5:=
	sys-libs/zlib:=
	media-libs/libpng:=
	media-libs/libjpeg-turbo:=
	>=dev-libs/expat-2.10.0
	dev-libs/gmp:=
	dev-libs/mpfr:=
	app-arch/bzip2
	app-arch/xz-utils
	app-crypt/libsecret
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/libffi:=
	dev-libs/libspnav
	media-libs/fontconfig
	media-libs/freetype
	media-libs/glu
	media-libs/gst-plugins-base:1.0
	media-libs/gstreamer:1.0
	media-libs/libglvnd[X]
	media-libs/libwebp:=
	media-libs/mesa[egl(+)]
	net-libs/webkit-gtk:4.1
	sys-apps/dbus
	sys-libs/ncurses:=
	sys-libs/readline:=
	virtual/libudev:=
	virtual/opengl
	x11-libs/cairo
	x11-libs/gtk+:3[X,wayland]
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libxkbcommon
	x11-libs/pango
	dev-libs/wayland
"
DEPEND="
	${COMMON_DEPEND}
	dev-libs/wayland-protocols
"
RDEPEND="
	${COMMON_DEPEND}
	media-plugins/gst-plugins-gtk:1.0
"
BDEPEND="
	>=dev-build/cmake-3.22
	dev-build/autoconf
	dev-build/automake
	dev-build/libtool
	dev-build/ninja
	dev-lang/nasm
	dev-lang/perl
	dev-util/patchelf
	dev-util/wayland-scanner
	dev-vcs/git
	kde-frameworks/extra-cmake-modules
	sys-devel/gettext
	virtual/pkgconfig
"

ORCA_PREFIX="/opt/orcaslicer"
QA_PREBUILT="${ORCA_PREFIX#/}/share/OrcaSlicer/tools/uv/uv"

orca_deps_prefix() {
	# deps/CMakeLists.txt installs into DESTDIR/usr/local/ outside a Flatpak.
	echo "${WORKDIR}/deps-prefix/usr/local"
}

orca_uv_cpu() {
	case ${ARCH} in
		amd64) echo x86_64 ;;
		arm64) echo aarch64 ;;
		*) die "uv is not available for ${ARCH}" ;;
	esac
}

orca_uv_dir() {
	echo "${WORKDIR}/uv-$(orca_uv_cpu)-unknown-linux-gnu"
}

src_unpack() {
	git-r3_src_unpack

	local dl="${WORKDIR}/dl"

	# EGIT_BRANCH names a branch of OrcaSlicer, and a single-branch clone looks for a pinned commit
	# on it. Clone these repositories whole (mirror), which also fetches the commit itself.
	local EGIT_BRANCH= EGIT_CLONE_TYPE=mirror

	# The wxWidgets fork, with the submodules deps/wxWidgets/wxWidgets.cmake asks for.
	local EGIT_SUBMODULES=( 3rdparty/catch 3rdparty/pcre 3rdparty/libwebp )
	git-r3_fetch "${ORCA_WX_REPO}" "${ORCA_WX_COMMIT}" "${CATEGORY}/${PN}/wxWidgets"
	git-r3_checkout "${ORCA_WX_REPO}" "${dl}/wxWidgets" "${CATEGORY}/${PN}/wxWidgets"

	# libdatachannel vendors plog, usrsctp and libjuice as submodules.
	EGIT_SUBMODULES=( '*' )
	git-r3_fetch "${ORCA_DATACHANNEL_REPO}" "${ORCA_DATACHANNEL_COMMIT}" "${CATEGORY}/${PN}/DataChannel"
	git-r3_checkout "${ORCA_DATACHANNEL_REPO}" "${dl}/DataChannel" "${CATEGORY}/${PN}/DataChannel"

	local dep folder url
	for dep in "${ORCA_DEP_ARCHIVES[@]}"; do
		folder=${dep%% *}
		url=${dep#* }
		mkdir -p "${dl}/${folder}" || die
		cp "${DISTDIR}/$(orca_dep_distfile ${folder} ${url})" "${dl}/${folder}/${url##*/}" || die
	done

	cd "${WORKDIR}" || die
	unpack "${PN}-uv-${ORCA_UV_VERSION}-$(orca_uv_cpu).tar.gz"
}

src_configure() {
	# The bundled dependencies are static archives linked into one binary: LTO across them is
	# untested upstream.
	filter-lto

	# deps/ is a CMake superbuild that has to be built and installed before OrcaSlicer configures,
	# because OrcaSlicer's find_package() calls look for it in CMAKE_PREFIX_PATH. It runs one
	# dependency at a time, each with the MAKEOPTS job count.
	export CMAKE_BUILD_PARALLEL_LEVEL=$(makeopts_jobs)
	local depsbuild="${S}/deps/build-ebuild"
	cmake -S "${S}/deps" -B "${depsbuild}" -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DDEP_DOWNLOAD_DIR="${WORKDIR}/dl" \
		-DDESTDIR="${WORKDIR}/deps-prefix" \
		-DDEP_WX_SHARED=ON \
		-DDEP_SYSTEM_PACKAGES="${ORCA_SYSTEM_DEPS}" \
		|| die "configuring the bundled dependencies failed"
	cmake --build "${depsbuild}" -j1 || die "building the bundled dependencies failed"

	local deps=$(orca_deps_prefix)
	local mycmakeargs=(
		-DCMAKE_INSTALL_PREFIX="${EPREFIX}${ORCA_PREFIX}"
		-DCMAKE_PREFIX_PATH="${deps}"
		# Boost and TBB come from Gentoo, which ships them shared only.
		-DSLIC3R_STATIC=OFF
		# cmake.eclass turns BUILD_SHARED_LIBS on, which makes the libraries in deps_src/ (Clipper2,
		# md4c, ...) shared. Nothing installs them: upstream links them into the binary.
		-DBUILD_SHARED_LIBS=OFF
		-DSLIC3R_FHS=ON
		-DSLIC3R_GTK=3
		-DBUILD_TESTS=OFF
		-DORCA_TOOLS=OFF
		-DwxWidgets_CONFIG_EXECUTABLE="${deps}/bin/wx-config"
		-DORCA_BUNDLED_UV_EXECUTABLE="$(orca_uv_dir)/uv"
	)
	# Without SLIC3R_STATIC the CA bundle lookup is off, but the bundled OpenSSL needs it too.
	append-cxxflags -DOPENSSL_CERT_OVERRIDE
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	# Compiles localization/i18n/*.po into resources/i18n, which the install copies.
	sh scripts/run_gettext.sh || die "compiling the translations failed"
}

src_install() {
	cmake_src_install

	local deps=$(orca_deps_prefix)
	local dest="${ED}${ORCA_PREFIX}"

	# Shared libraries of the bundled dependencies: FFmpeg in lib/, wxWidgets in lib64/. The
	# install rules for Linux also copy the FFmpeg libraries to bin/ and to the top folder: keep
	# one copy, in lib/.
	rm -f "${dest}"/bin/lib*.so* "${dest}"/lib*.so* || die
	mkdir -p "${dest}/lib" || die
	find "${deps}/lib" "${deps}/lib64" -maxdepth 1 -name 'lib*.so*' -exec cp -a {} "${dest}/lib/" \; || die
	local lib
	for lib in "${dest}"/lib/*.so*; do
		[[ -L ${lib} ]] || patchelf --set-rpath '$ORIGIN' "${lib}" || die
	done

	# wxWebView's WebKit extension. wx looks for it in its build prefix, then in the folder above
	# the executable's, so it goes in the top folder of the install.
	local webext=( "${deps}"/lib64/wx/*/web-extensions/webkit2_ext*.so )
	[[ -f ${webext[0]} ]] || die "the wxWebView extension was not built"
	cp "${webext[0]}" "${dest}/" || die
	patchelf --set-rpath '$ORIGIN/lib' "${dest}/${webext[0]##*/}" || die

	# The bundled Python runtime, where the binary's install RPATH expects it. The plugin
	# manager looks for it in the resources folder, so link it there too.
	cp -a "${deps}/libpython" "${dest}/" || die
	rm -rf "${dest}/libpython/include" || die
	find "${dest}/libpython" -name '*.a' -delete || die
	dosym ../../libpython "${ORCA_PREFIX}/share/OrcaSlicer/python"

	patchelf --set-rpath '$ORIGIN/../lib:$ORIGIN/../libpython/lib' "${dest}/bin/orca-slicer" || die

	dosym "../..${ORCA_PREFIX}/bin/orca-slicer" /usr/bin/orca-slicer

	# Desktop integration goes where desktops look for it, not under /opt.
	domenu "${dest}/share/applications/com.orcaslicer.OrcaSlicer.desktop"
	rm -r "${dest}/share/applications" || die
	local size
	for size in 32 128 192; do
		newicon -s ${size} "${S}/resources/images/OrcaSlicer_${size}px.png" OrcaSlicer.png
	done
	doicon -s scalable "${S}/resources/images/OrcaSlicer.svg"
	rm -r "${dest}/share/icons" || die
	insinto /usr/share/metainfo
	doins "${S}/scripts/flatpak/com.orcaslicer.OrcaSlicer.metainfo.xml"
}
