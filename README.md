# OrcaSlicer Gentoo overlay

An ebuild repository with `media-gfx/orcaslicer`, a live (`-9999`) ebuild that builds
[OrcaSlicer](https://github.com/OrcaSlicer/OrcaSlicer) from source with Portage.

## Use it

Register the repository, for example in `/etc/portage/repos.conf/orcaslicer.conf`:

```ini
[orcaslicer]
location = /var/db/repos/orcaslicer
sync-type = git
sync-uri = https://github.com/Waillant/OrcaSlicer-gentoo-overlay.git
auto-sync = yes
```

or with `eselect repository add orcaslicer git https://github.com/Waillant/OrcaSlicer-gentoo-overlay.git`.
Then sync it, accept the live ebuild and install it:

```sh
emaint sync -r orcaslicer
echo 'media-gfx/orcaslicer::orcaslicer **' >> /etc/portage/package.accept_keywords/orcaslicer
emerge --ask media-gfx/orcaslicer::orcaslicer
```

The `::orcaslicer` suffix matters when another configured repository also has a
`media-gfx/orcaslicer`.

## What it builds

The ebuild clones OrcaSlicer from `EGIT_REPO_URI`/`EGIT_BRANCH`, which point at a branch carrying
the `deps/` and CMake options the ebuild relies on (`DEP_SYSTEM_PACKAGES`, `DEP_WX_SHARED` and
others) until they are merged upstream.

Portage has no network access while it builds, so the ebuild lists every source that `deps/`
would download (`ORCA_DEP_ARCHIVES` and the two git dependencies) and stages them in
`DEP_DOWNLOAD_DIR` before the build, the way the Flatpak manifest does.

- **From Gentoo:** Boost, oneTBB, zlib, libpng, libjpeg-turbo, expat, GMP and MPFR, named in
  `DEP_SYSTEM_PACKAGES`.
- **Bundled:** the rest of `deps/`. Gentoo lacks the version OrcaSlicer needs (Eigen 5, OCCT 8,
  FFmpeg 7, Python 3.12, the wxWidgets fork, CGAL 6.2), the Gentoo package lacks a library
  OrcaSlicer links (Qhull's `libqhullcpp`), or the dependency links the bundled OpenSSL and curl
  (the Python runtime and libdatachannel).

Gentoo's Boost and TBB are shared libraries, so OrcaSlicer is built with `SLIC3R_STATIC=OFF`,
which needs the shared wxWidgets that `DEP_WX_SHARED` builds. OrcaSlicer's own libraries in
`deps_src/` stay static (`BUILD_SHARED_LIBS=OFF`, which `cmake.eclass` would otherwise turn on).
Everything installs into `/opt/orcaslicer`: the binary, its resources, the shared libraries of the
bundled dependencies, the bundled Python runtime and wxWebView's WebKit extension.
`/usr/bin/orca-slicer` links to the binary, and the desktop file, icons and metainfo go under
`/usr/share`.

## Keep it current

When a recipe in OrcaSlicer's `deps/` changes its URL or version, change `ORCA_DEP_ARCHIVES` (or
the git commits below it) to match and regenerate the Manifest with
`ebuild media-gfx/orcaslicer/orcaslicer-9999.ebuild manifest`. When `ORCA_UV_VERSION` in
OrcaSlicer's `CMakeLists.txt` changes, change it in the ebuild too.
