#!/usr/bin/env perl
# Check the narrow output grammar on both sides of the VM boundary.
use v5.36;
use Fcntl        qw(O_RDONLY O_NOFOLLOW O_NONBLOCK S_ISREG);
use MIME::Base64 qw(decode_base64);

my %primary = (
    swival => [
        'swival-1.9.4.tar.gz', 2437059,
        '7cd58b622585d727e712ba9349b2bc015862a5c7409bf625a6058eeb72d7ffef'
    ],
    'soft-serve' => [
        'soft-serve-v0.12.4.zip', 421577,
        'ef03f748423b553e0fbd82da2680cc56b37fb138d68736bcf720254100ff806d'
    ],
    'simplex-chat' => [
        'hackage/simplex-chat-7.2.0.1-e34dc95a.tar.gz',
        230775230,
        '58296e4fd1b38dc922674d34729c8f22b56b369ebe8719c138ac5ee2982af352'
    ],
    simplexmq => [
        'hackage/simplexmq-7.2.2.0-ad705f55.tar.gz',
        5043105,
        'b886d4321dc342be394f9b2d3f6cdfcf890841caeb8271718815c69ab1783cc9'
    ]
);

my ( $name, $path, $original ) = @ARGV;
die "usage: $0 PORT FILE ORIGINAL_DISTINFO\n"
  unless @ARGV == 3 && exists $primary{$name};
my ( $archive, $bytes, $digest ) = $primary{$name}->@*;
my $limit = 262144;
my $cabal = $name eq 'simplexmq' || $name eq 'simplex-chat';

sub read_lines ($file) {
    sysopen my $fh, $file, O_RDONLY | O_NOFOLLOW | O_NONBLOCK
      or die "open: $!\n";
    my @s = stat $fh;
    die "invalid metadata file\n"
      unless @s
      && S_ISREG( $s[2] )
      && $s[3] == 1
      && $s[4] == $>
      && $s[7] > 0
      && $s[7] <= $limit;
    my $length = read $fh, my $text, $limit + 1;
    die "invalid metadata text\n"
      unless defined $length
      && $length == $s[7]
      && $text =~ /\A[\t\n\x20-\x7e]*\n\z/;
    return split /\n/, $text;
}

sub check_distinfo (@lines) {
    my %previous;
    for ( read_lines($original) ) {
        /\A(SHA256|SIZE) \(([^()]+)\) = (\S+)\z/ or die "invalid prior entry\n";
        $previous{$1}{$2} = $3;
    }
    my %seen;
    for (@lines) {
        /\A(SHA256|SIZE) \(([a-zA-Z0-9_!+.\@\/-]+)\) = (\S+)\z/
          or die "invalid distinfo line\n";
        my ( $type, $file, $value ) = ( $1, $2, $3 );
        die "invalid distribution path\n"
          if $file =~ m{(?:\A|/)\.{0,2}(?:/|\z)} || $seen{$file}{$type};
        die "unexpected distribution file\n"
          unless $file eq $archive
          || ( $name eq 'soft-serve'
            && $file =~ m{\Ago_modules/.+/\@v/v[^/]+\.(?:zip|mod)\z} )
          || ( $cabal
            && $file =~ m{\Ahackage/[^/]+\.(?:tar\.gz|cabal)\z} );
        die "invalid checksum or size\n"
          unless $type eq 'SIZE'
          ? $value =~ /\A[1-9][0-9]*\z/
          : $value =~ m{\A[A-Za-z0-9+/]{43}=\z};
        die "existing distfile changed\n"
          if exists $previous{$type}{$file}
          && $previous{$type}{$file} ne $value;
        $seen{$file}{$type} = $value;
    }
    die "incomplete distinfo\n" if grep { keys(%$_) != 2 } values %seen;
    die "unexpected primary archive\n"
      unless exists $seen{$archive}
      && $seen{$archive}{SIZE} eq $bytes
      && unpack( 'H*', decode_base64( $seen{$archive}{SHA256} ) ) eq $digest;
    if ( $name eq 'simplex-chat' ) {
        my $mq =
'hackage/simplex-chat-simplexmq-3c607d362bc8b0734799a92773ae1adf83e2565d.tar.gz';
        die "unexpected vendored archive\n"
          unless exists $seen{$mq}
          && $seen{$mq}{SIZE} eq '5088050'
          && unpack( 'H*', decode_base64( $seen{$mq}{SHA256} ) ) eq
          '8372021f3815dfd7e3de77ec2e00928a058a5908c47efc47d3d56875771810b0';
    }
}

sub check_include (@lines) {
    my $go      = $name eq 'soft-serve';
    my $module  = qr{[A-Za-z0-9_!.-]+(?:/[A-Za-z0-9_!.-]+)*};
    my $version = qr{v[0-9][0-9A-Za-z.+-]*};
    my $package = qr{[a-zA-Z0-9][a-zA-Z0-9-]*};
    my @sections =
      $go ? qw(MODGO_MODULES MODGO_MODFILES) : qw(MODCABAL_MANIFEST);
    my %packages;
    for my $section (@sections) {
        shift @lines while @lines && !length $lines[0];
        die "unexpected manifest header\n"
          unless @lines && shift(@lines) =~ /\A\Q$section\E\h*=\h*\\\z/;
        while (1) {
            die "truncated manifest\n" unless @lines;
            my $line = shift @lines;
            my $more = $line =~ s/\h+\\\z//;
            if ($go) {
                die "invalid module row\n"
                  unless $line =~ m{\A\h+$module\h+$version\z}
                  && $line !~ m{(?:\h|/)\.{1,2}(?:/|\h)};
            }
            else {
                die "invalid Cabal row\n"
                  unless $line =~
                  /\A\h+($package)\h+[0-9]+(?:\.[0-9]+)*\h+[0-9]+\z/;
                die "duplicate Cabal package: $1\n" if $packages{$1}++;
            }
            last unless $more;
        }
    }
    die "unexpected extra manifest entries\n" if @lines;
}

if ( $path =~ m{(?:\A|/)distinfo\z} ) {
    check_distinfo( read_lines($path) );
}
elsif (( $name eq 'soft-serve' && $path =~ m{(?:\A|/)modules\.inc\z} )
    || ( $cabal && $path =~ m{(?:\A|/)cabal\.inc\z} ) )
{
    check_include( read_lines($path) );
}
else {
    die "unexpected candidate\n";
}
