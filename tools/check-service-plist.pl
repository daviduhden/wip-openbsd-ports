#!/usr/bin/env perl
# Inspect the native, expanded packing list without creating a package.
use v5.36;

die "usage: $0 port expanded-plist user.list\n" unless @ARGV == 3;
my ( $port, $path, $registry ) = @ARGV;
die "expected an unprivileged OpenBSD guest\n"
  unless $^O eq 'openbsd' && $> != 0;
require OpenBSD::PackingList;

my ( $account, $id, $mode, $home, @samples, %files );
if ( $port eq 'net/simplexmq' ) {
    ( $account, $id, $mode, $home ) =
      ( '_simplexmq', 907, '0750', '/var/simplex' );
    for my $base ( '/etc/simplex', $home ) {
        push @samples, $base, "$base/smp-server", "$base/xftp-server";
    }
    for my $service (qw(smp xftp)) {
        $files{"/etc/rc.d/${service}_server"}           = 'RcScript';
        $files{"/usr/local/bin/$service-server"}        = 'Binary';
        $files{"/usr/local/man/man1/$service-server.1"} = 'Manpage';
    }
}
elsif ( $port eq 'net/xd-torrent' ) {
    ( $account, $id, $mode, $home ) = ( '_xd', 908, '0700', '/var/xd' );
    @samples =
      ( $home, map { "$home/$_" } qw(downloads metadata seeding storage) );
    %files = (
        '/etc/rc.d/xd'          => 'RcScript',
        '/usr/local/bin/XD'     => 'Binary',
        '/usr/local/bin/XD-CLI' => 'File'
    );

    # Read the rc template as data. Do not source or start the service.
    open my $rc, '<', 'pkg/xd.rc' or die "open pkg/xd.rc: $!";
    my $script = do { local $/; <$rc> };
    close $rc or die "close pkg/xd.rc: $!";
    my $start = <<'START';
rc_start() {
	rc_exec "XD_RPC_ADDRESS=unix:${LOCALSTATEDIR}/xd/rpc.sock ${daemon} ${daemon_flags}"
}
START
    die "XD must start as its service account on the private socket\n"
      unless $script =~ /^daemon_user="_xd"$/m && index( $script, $start ) >= 0;
}
else {
    die "unexpected port\n";
}

open my $fh, '<', $registry or die "open user.list: $!";
my $rows = 0;
while (<$fh>) {
    next unless /^\d+\s+\S/;
    my ( $number, $user, $group, $origin ) = split;
    next
      unless $number == $id
      || $user eq $account
      || ( $group // '' ) eq $account;
    die "$port: conflicting account registry entry\n"
      unless $number == $id
      && $user eq $account
      && $group eq $account
      && $origin eq $port;
    $rows++;
}
close $fh or die "close user.list: $!";
die "$port: expected one account registry entry\n" unless $rows == 1;

my $plist  = OpenBSD::PackingList->fromfile($path) or die "read $path: $!";
my $users  = $plist->{users}  // [];
my $groups = $plist->{groups} // [];
die "$port: incorrect service account\n"
  unless @$users == 1
  && $users->[0]->name eq $account
  && $users->[0]{uid} eq $id
  && $users->[0]{group} eq $id
  && $users->[0]{home} eq $home
  && $users->[0]{shell} eq '/sbin/nologin'
  && @$groups == 1
  && $groups->[0]->name eq $account
  && $groups->[0]{gid} eq $id;

my %directories = map { $_ => 1 } @samples;
for my $item ( @{ $plist->{items} } ) {
    next unless $item->isa('OpenBSD::PackingElement::FileObject');
    my $name = $item->fullname;
    if ( $item->isa('OpenBSD::PackingElement::Sampledir') ) {
        die "$port: unexpected service directory $name\n"
          unless delete $directories{$name};
        die "$port: incorrect permissions for $name\n"
          unless ( $item->{owner} // '' ) eq $account
          && ( $item->{group} // '' ) eq $account
          && ( $item->{mode}  // '' ) eq $mode;
        next;
    }
    die "$port: inherited service permissions on $name\n"
      if grep { defined $item->{$_} } qw(owner group mode);
    next if $name =~ m{^/usr/local/share/doc/};
    my $type = delete $files{$name};
    die "$port: unexpected entry $name\n"
      unless defined $type && ref($item) eq "OpenBSD::PackingElement::$type";
}
die "$port: missing required entries\n" if keys %files || keys %directories;
say "$port: verified account, package files and service directories";
