# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# Pulled from jaredallard's overlay to GURU

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="Password Manager"
HOMEPAGE="https://1password.com"
SRC_URI="
	amd64? ( https://downloads.1password.com/linux/tar/stable/x86_64/${PN}-${PV}.x64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( https://downloads.1password.com/linux/tar/stable/aarch64/${PN}-${PV}.arm64.tar.gz -> ${P}-arm64.tar.gz )"

LICENSE="all-rights-reserved"
SLOT="0"

KEYWORDS="~amd64 ~arm64"
RESTRICT="bindist mirror strip"

DEPEND="
	x11-misc/xdg-utils
	acct-group/onepassword
	acct-group/onepassword-mcp
"
RDEPEND="${DEPEND}"

QA_PREBUILT="/opt/1Password/*"

src_unpack() {
	default
	if use amd64; then
		mv ${P}.x64 ${P} || die
	elif use arm64; then
		mv ${P}.arm64 ${P} || die
	fi
}

src_install() {
	for size in 32 64 256 512 ; do
		doicon -s ${size} resources/icons/hicolor/${size}x${size}/apps/1password.png
	done

	domenu resources/com.onepassword.OnePassword.desktop

	dodir /opt/1Password

	insinto /opt/1Password
	doins -r .

	exeinto /opt/1Password/
	doexe 1password 1Password-{BrowserSupport,Crash-Handler,LastPass-Exporter} op-ssh-sign 1password-mcp pam-mcp
	doexe chrome-sandbox chrome_crashpad_handler *.so* *.sh

	insinto /etc/1password/
	insopts -m0755
	doins resources/custom_allowed_browsers

	# Fill in policy kit file with a list of (the first 10) human users of
	# the system.
	dodir /usr/share/polkit-1/actions
	local policy_owners
	policy_owners="$(cut -d: -f1,3 /etc/passwd \
		| grep -E ':[0-9]{4}$' \
		| cut -d: -f1 \
		| head -n 10 \
		| sed 's/^/unix-user:/' \
		| tr '\n' ' ')"
	sed -e "s/\${POLICY_OWNERS}/${policy_owners}/" \
		"${ED}/opt/1Password/com.1password.1Password.policy.tpl" \
		> "${ED}/usr/share/polkit-1/actions/com.1password.1Password.policy" ||
		die "Failed to create policy file"

	fperms 644 /usr/share/polkit-1/actions/com.1password.1Password.policy

	dosym -r /opt/1Password/1password /usr/bin/1password
	dosym -r /opt/1Password/op-ssh-sign /usr/bin/op-ssh-sign
	dosym -r /opt/1Password/1password-mcp /usr/bin/1password-mcp
	# Preserve the pre-rename binary name for existing MCP client configs.
	dosym 1password-mcp /opt/1Password/onepassword-mcp

	# chrome-sandbox requires the setuid bit to be specifically set.
	# See https://github.com/electron/electron/issues/17972
	fperms 4755 /opt/1Password/chrome-sandbox

	# This gives no extra permissions to the binary. It only hardens it against environmental tampering.
	fowners root:onepassword /opt/1Password/1Password-BrowserSupport
	fperms g+s /opt/1Password/1Password-BrowserSupport

	# Lets 1Password verify connecting MCP peers via SO_PEERCRED.
	fowners root:onepassword-mcp /opt/1Password/1password-mcp
	fperms g+s /opt/1Password/1password-mcp

	# The PAM child uses the same peer GID checks as the MCP parent.
	fowners root:onepassword-mcp /opt/1Password/pam-mcp
	fperms 2755 /opt/1Password/pam-mcp
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "1Password CLI" app-misc/1password-cli
}
