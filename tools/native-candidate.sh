#!/bin/sh
# Run only under the unprivileged account in the disposable OpenBSD guest.
set -eu
umask 077
export PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin LC_ALL=C
test "$(uname -sr)" = 'OpenBSD 8.0'
test "$(id -u)" -ne 0
test -f /usr/X11R6/man/mandoc.db

input=$PWD
name=$(cat port-selection)
case "$name" in
check|service-tests) ;;
swival) port=devel/swival ;;
soft-serve) port=devel/soft-serve ;;
simplexmq|simplex-chat)
	port=net/$name
	if [ "${1-}" = parity ]; then
		index_hash=$(cat index-hash)
		ghc_version=$(ghc --numeric-version)
		cabal_version=$(cabal --numeric-version)
		exec perl tools/check-simplex-parity.pl \
			--ghc-version "$ghc_version" --cabal-version "$cabal_version" \
			--index-state "latest available, 01-index.tar SHA256 $index_hash"
	fi
	;;
*) exit 1 ;;
esac

work=$(mktemp -d "$HOME/metadata.XXXXXXXX")
export PORTSDIR="$work/ports" DISTDIR="$work/distfiles"
export WRKOBJDIR="$work/pobj" PACKAGE_REPOSITORY="$work/packages"
mkdir "$DISTDIR" "$WRKOBJDIR" "$PACKAGE_REPOSITORY"
(
	cd "$work"
	site=https://cdn.openbsd.org/pub/OpenBSD/8.0
	ftp -V "$site/SHA256.sig" "$site/ports.tar.gz"
	signify -Cp /etc/signify/openbsd-80-base.pub -x SHA256.sig ports.tar.gz
	test "$(sha256 -q ports.tar.gz)" = 7ce3cbd97a19505491a09805be75add594d750cf4abd29b5988c25f1eabc8b28
	tar xzf ports.tar.gz
)
if [ "$name" = service-tests ]; then
	set -- sysutils/hw-probe net/xd-torrent
	perl tools/port-preflight.pl --official-tree "$PORTSDIR" "$@"
	ksh fetch-ports.ksh --copy-only "$PORTSDIR" "$@"
	for port do
		cd "$PORTSDIR/$port"
		test "$(make show=PORTSDIR)" = "$PORTSDIR"
		test "$(make show=WRKOBJDIR)" = "$WRKOBJDIR"
		make checksum
		make extract
		make patch
		src=$(make show=WRKSRC)
		case "$src" in
		"$WRKOBJDIR"/*) ;;
		*) exit 1 ;;
		esac
		case "$port" in
		sysutils/hw-probe)
			test "$(make show=GH_TAGNAME)" = 1.6.6
			perl "$input/tools/t/port-multipart.t" "$src/hw-probe.pl"
			;;
		net/xd-torrent)
			test "$(make show=MODGO_VERSION)" = v0.4.8
			test "$(make show=LOCALSTATEDIR)" = /var
			make print-plist > "$work/expanded"
			perl "$input/tools/check-service-plist.pl" "$port" "$work/expanded" \
			    "$PORTSDIR/infrastructure/db/user.list"
			test "$(sha256 -q "$src/cmd/xd/xd.go")" = b2c35a2dccf11a0d8ec056c19397d6c55844095c14baf73dcf75b7527f21b764
			# Isolate the real RPC loader and INI parser from the daemon.
			root="$work/rpc-check"
			mkdir -p "$root/lib/config" "$root/lib/configparser" "$work/go-home"
			cp "$src/go.mod" "$src/go.sum" "$root/"
			cp "$src/lib/config/rpc.go" "$input/tools/xd-rpc-openbsd_test.go" "$root/lib/config/"
			cp "$src/lib/configparser/configparser.go" "$root/lib/configparser/"
			cd "$root"
			env -i HOME="$work/go-home" PATH=/bin:/usr/bin:/usr/local/bin LC_ALL=C \
			    GOENV=off GOWORK=off GOPROXY=off GOTOOLCHAIN=local CGO_ENABLED=0 \
			    go test -v -mod=readonly -count=1 -timeout=30s ./lib/config
			;;
		esac
	done
	exit 0
fi
if [ "$name" = check ]; then
	set -- devel/soft-serve devel/swival net/simplexmq net/xd-torrent sysutils/hw-probe
	perl tools/port-preflight.pl --official-tree "$PORTSDIR" "$@"
	ksh fetch-ports.ksh --copy-only "$PORTSDIR" "$@"
	failed=0
	for port do
		cd "$PORTSDIR/$port"
		printf 'Checking %s\n' "$port"
		for rc in pkg/*.rc; do
			[ -f "$rc" ] || continue
			ksh -n "$rc"
		done
		pkg=$(make show=FULLPKGNAME)
		test -n "$pkg"
		printf '%s\n' "$pkg"
		if [ "$port" = net/simplexmq ]; then
			targets=$(make show=MODCABAL_EXECUTABLES)
			test "$targets" = 'smp-server xftp-server'
			make show=SIMPLEXMQ_CABAL_COMMON_OPTIONS > "$work/common"
			grep -F 'flags: -swift -client_postgres -server_postgres -client_library' "$work/common" >/dev/null
		fi
		make print-plist > "$work/expanded"
		if ! perl -I"$PORTSDIR/infrastructure/lib" "$input/tools/check-package-readme.pl" \
		    "$port" "$work/expanded"; then
			failed=1
		fi
		case "$port" in
		net/simplexmq|net/xd-torrent)
			perl "$input/tools/check-service-plist.pl" "$port" "$work/expanded" \
			    "$PORTSDIR/infrastructure/db/user.list"
			;;
		esac
		make show=MAKESUMFILES > "$work/inputs"
		awk '{ for (i = 1; i <= NF; i++) print $i }' "$work/inputs" > "$work/names"
		sort -u "$work/names" > "$work/expected"
		test -s "$work/expected"
		sed -En 's@^SHA256 \((.+)\) = [A-Za-z0-9+/]{43}=$@\1@p' distinfo > "$work/SHA256"
		sed -En 's@^SIZE \((.+)\) = [0-9]+$@\1@p' distinfo > "$work/SIZE"
		for field in SHA256 SIZE; do
			sort "$work/$field" > "$work/recorded"
			if ! cmp -s "$work/expected" "$work/recorded"; then
				printf '%s has inconsistent %s entries in distinfo\n' "$port" "$field" >&2
				failed=1
			fi
		done
	done
	exit "$failed"
fi

perl tools/port-preflight.pl --official-tree "$PORTSDIR" "$port"
ksh fetch-ports.ksh --copy-only "$PORTSDIR" "$port"
cd "$PORTSDIR/$port"
test "$(make show=PORTSDIR)" = "$PORTSDIR"
test "$(make show=WRKOBJDIR)" = "$WRKOBJDIR"

check_text() {
	perl "$input/tools/check-candidate.pl" "$name" "$1" "$input/$port/distinfo"
}

refresh() {
	make makesum > "$work/makesum.log"
	check_text distinfo
	make show=MAKESUMFILES > "$work/inputs"
	awk '{ for (i = 1; i <= NF; i++) print $i }' "$work/inputs" > "$work/names"
	sort -u "$work/names" > "$work/expected"
	sed -En 's@^SHA256 \((.+)\) = .+$@\1@p' distinfo > "$work/recorded"
	cmp "$work/expected" "$work/recorded"
	make checksum
}

# Re-evaluate the generated include in a fresh work tree before exporting it.
recheck() {
	export WRKOBJDIR="$work/recheck"
	mkdir "$WRKOBJDIR"
	test "$(make show=WRKOBJDIR)" = "$WRKOBJDIR"
	refresh
	make extract
	make patch
}

case "$name" in
swival)
	test "$(make show=MODPY_DISTV)" = 1.9.4
	refresh
	# 8.0 lacks the required hatchling. Replay the patches separately.
	printf '%s\n' 'Source replay only. Native extract and patch require py3-hatchling >=1.33.0.'
	(
		cd "$work"
		tar xzf "$DISTDIR/swival-1.9.4.tar.gz"
		cd swival-1.9.4
		for diff in "$PORTSDIR/$port"/patches/patch-*; do
			patch -f -F0 -p0 < "$diff"
		done
		env -i HOME="$work" PATH=/bin:/usr/bin:/usr/local/bin LC_ALL=C \
		    /usr/local/bin/python3.14 -I -S -B "$input/tools/check-swival-auth.py"
	)
	set -- distinfo
	;;
soft-serve)
	test "$(make show=MODGO_VERSION)" = v0.12.4
	export GOTOOLCHAIN=local GOENV=off GOPROXY=https://proxy.golang.org
	go version
	root=$(make show=WRKDIST)
	src=$(make show=WRKSRC)
	test -n "$src"
	test "$root" = "$src"
	refresh
	make extract
	make patch
	test "$(sha256 -q "$src/go.mod")" = 844bdbdb6f814b67c6a872b745ab30ff081b2535c1bc9abea4aaaa89436eae54
	ftp -V -o "$work/reviewed.mod" https://proxy.golang.org/github.com/charmbracelet/soft-serve/@v/v0.12.4.mod
	cmp "$work/reviewed.mod" "$src/go.mod"
	make modgo-gen-modules > "$work/modules.raw"
	# The module generator prints a blank separator after its last section.
	sed -e '$ {' -e '/^$/d' -e '}' "$work/modules.raw" > "$work/modules.inc"
	check_text "$work/modules.inc"
	cp "$work/modules.inc" modules.inc
	recheck
	set -- distinfo modules.inc
	;;
simplexmq|simplex-chat)
	if [ "$name" = simplexmq ]; then
		test "$(make show=MODCABAL_VERSION)" = 7.2.2.0
		test "$(make show=GH_COMMIT)" = ad705f55510defbded8849c1293cf018285458fb
	else
		test "$(make show=MODCABAL_VERSION)" = 7.2.0.1
		test "$(make show=GH_COMMIT)" = e34dc95a4b37c62f7766f13c6cef7d532eca2e28
	fi
	refresh
	make extract
	make patch
	# The recipe solves both dry-run plans and merges them into cabal.inc.
	make cabal-inc
	check_text cabal.inc
	index=$(make show=CABAL_INC_HOME)/.cabal/packages/hackage.haskell.org/01-index.tar
	test -s "$index"
	sha256 -q "$index" > "$input/index-hash"
	recheck
	# The post-patch hook skips dependency versions absent from the tree.
	wrk=$(make show=WRKDIR)
	network=$(make show=NETWORK_V)
	unix_time=$(make show=UNIX_TIME_V)
	entropy=$(make show=ENTROPY_V)
	cmp files/network/HsNetworkConfig.h "$wrk/network-$network/include/HsNetworkConfig.h"
	cmp files/unix-time/UnixTimeConfig.h "$wrk/unix-time-$unix_time/cbits/config.h"
	grep -Eiq '^build-type:[[:space:]]+Simple[[:space:]]*$' "$wrk/entropy-$entropy/entropy.cabal"
	cp cabal.inc distinfo "$input/$port/"
	set -- distinfo cabal.inc
	;;
esac

mkdir "$HOME/result"
cp "$@" "$HOME/result/"
