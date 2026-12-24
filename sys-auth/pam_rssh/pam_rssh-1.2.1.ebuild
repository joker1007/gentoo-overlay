# Copyright 2025 Gentoo Authors
# Distributed under the terms of the MIT License

EAPI=8

CRATES="
	base64@0.22.1
	bitflags@2.11.1
	byteorder@1.5.0
	cc@1.2.62
	cfg-if@1.0.4
	deranged@0.5.8
	find-msvc-tools@0.1.9
	foreign-types-shared@0.1.1
	foreign-types@0.3.2
	futures@0.1.31
	hostname@0.4.2
	itoa@1.0.18
	libc@0.2.186
	log@0.4.30
	memchr@2.8.0
	multisock@1.0.0
	num-conv@0.2.2
	num_threads@0.1.7
	openssl-macros@0.1.1
	openssl-sys@0.9.116
	openssl@0.10.80
	pam-bindings@0.2.1
	pkg-config@0.3.33
	powerfmt@0.2.0
	proc-macro2@1.0.106
	pwd@1.4.0
	quote@1.0.45
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	shlex@1.3.0
	subst@0.3.8
	syn@2.0.117
	syslog@7.0.0
	thiserror-impl@1.0.69
	thiserror@1.0.69
	time-core@0.1.8
	time-macros@0.2.27
	time@0.3.47
	unicode-ident@1.0.24
	unicode-width@0.1.14
	vcpkg@0.2.15
	windows-link@0.2.1
"

inherit cargo pam

DESCRIPTION="PAM module for SSH agent based authentication"
HOMEPAGE="https://github.com/z4yx/pam_rssh"

SSH_AGENT_COMMIT="802b94ccf2e00ac33a3863300d0769f02b62d807"
SRC_URI="
	https://github.com/z4yx/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/z4yx/ssh-agent.rs/archive/${SSH_AGENT_COMMIT}.tar.gz -> ssh-agent.rs-${SSH_AGENT_COMMIT}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+=" Apache-2.0 CC-PD MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

DEPEND="
	dev-libs/openssl:=
	sys-libs/pam
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

PATCHES=(
	"${FILESDIR}/${P}-cargo-fix.patch"
)

src_install() {
	newpammod "target/release/libpam_rssh.so" pam_rssh.so
	einstalldocs
}
