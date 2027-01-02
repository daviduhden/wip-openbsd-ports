#!/usr/bin/env perl
# Check the README entry alone. A partial tree cannot drive update-plist.
use v5.36;
use File::Temp qw(tempdir);

die "usage: $0 port expanded-plist\n" unless @ARGV == 2;
my ( $port, $path ) = @ARGV;
die "expected an unprivileged OpenBSD guest\n"
  unless $^O eq 'openbsd' && $> != 0;
require OpenBSD::PackingList;
require OpenBSD::Subst;
require OpenBSD::ReverseSubst;

sub value ($key) {
    open my $pipe, '-|', 'make', "show=$key" or die "query $key: $!";
    my @value = <$pipe>;
    close $pipe or die "make show=$key failed\n";
    die "expected a single value for $key\n" unless @value == 1;
    chomp $value[0];
    return $value[0];
}

my $subst =
  OpenBSD::ReverseSubst->new( { dont_backsubst => [qw(FULLPKGNAME PKGSTEM)] } );
my %vars;
for my $key (qw(PREFIX LOCALBASE FULLPKGNAME PKGSTEM)) {
    $vars{$key} = value($key);
    $subst->add( $key, $vars{$key} );
}
my $stem   = $vars{PKGSTEM};
my $base   = $vars{LOCALBASE};
my $folder = value('_README_DIR');
die "unexpected package location\n"
  unless $base eq '/usr/local'
  && $base eq $vars{PREFIX}
  && $folder eq "$base/share/doc/pkg-readmes"
  && $stem =~ /\A[\w.+-]+\z/;

# These five templates use only PKGSTEM. Expand into a private guest tree.
my $work = tempdir( CLEANUP => 1 );
my $mode = value('SHAREMODE');
my $out  = "$work/$stem";
system $^X, "$ENV{PORTSDIR}/infrastructure/bin/pkg_subst",
  "-DPKGSTEM=$stem", '-m', $mode, '-c', 'pkg/README', $out;
die "$port: README expansion failed\n" if $? != 0;
open my $fh, '<', $out or die "open README: $!";
my $body = do { local $/; <$fh> };
close $fh or die "close README: $!";
die "$port: incomplete README\n" unless $body =~ /\Q$stem\E/ && $body !~ /\$\{/;

my $dest  = "$folder/$stem";
my $entry = $subst->do_backsubst( substr( $dest, length($base) + 1 ) );
die "$port: unexpected README substitution\n"
  unless $entry eq 'share/doc/pkg-readmes/${PKGSTEM}';
say "README entry for $port $entry";
my $list = OpenBSD::PackingList->fromfile($path) or die "read $path: $!";
my @docs = grep {
         $_->isa('OpenBSD::PackingElement::FileObject')
      && $_->fullname =~ m{^\Q$folder\E/}
} @{ $list->{items} };
die "$port: missing or incorrect package README\n"
  unless @docs == 1
  && $docs[0]->fullname eq $dest
  && ref( $docs[0] ) eq 'OpenBSD::PackingElement::File';
die "$port: README inherits service permissions\n"
  if grep { defined $docs[0]{$_} } qw(owner group mode);
