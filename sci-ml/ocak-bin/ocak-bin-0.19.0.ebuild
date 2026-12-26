# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature systemd

DESCRIPTION="Vulkan LLM inference engine and OpenAI/Anthropic compatible API server"
HOMEPAGE="https://github.com/Mechres/ocak"
SRC_URI="https://github.com/Mechres/ocak/releases/download/v${PV}/ocak-v${PV}-x86_64-linux.tar.gz -> ${P}-x86_64-linux.tar.gz"
S="${WORKDIR}"

LICENSE="MIT"
# Statically linked Rust crates, see THIRD-PARTY-LICENSES.txt
LICENSE+=" Apache-2.0 BSD CDLA-Permissive-2.0 ISC MPL-2.0 Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip test"

# Only libc, libm and libgcc_s are NEEDED; libvulkan.so.1 is dlopen()ed via ash.
# The binaries require GLIBC_2.43 symbol versions.
RDEPEND="
	elibc_glibc? ( >=sys-libs/glibc-2.43 )
	media-libs/vulkan-loader
"

QA_PREBUILT="usr/bin/ocak usr/bin/ocakd"

src_install() {
	dobin ocak ocakd
	dodoc README.md THIRD-PARTY-LICENSES.txt
	systemd_douserunit "${FILESDIR}"/ocakd.service
}

pkg_postinst() {
	optfeature "HIP (ROCm) backend (--backend hip)" dev-util/hip
}
