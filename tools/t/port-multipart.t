#!/usr/bin/env perl
use v5.36;
use FindBin qw($Bin);
use Test::More;

# Treat both the patch and the optional patched source as data. Loading
# hw-probe could collect or submit an inventory.
die "usage: $0 [patched-hw-probe.pl]\n" if @ARGV > 1;
my $full = @ARGV == 1;
my $input =
  $full ? $ARGV[0] : "$Bin/../../sysutils/hw-probe/patches/patch-hw-probe_pl";
open my $fh, '<', $input or die "open $input: $!";
my ( $routine, %text, @file, @flags );
while (<$fh>) {
    if ($full) {
        $routine = $1 if /^sub\s+(\w+)/;
        next
          unless defined $routine
          && $routine =~
          /\A(?:generateGroup|remindGroup|uploadData|setupMonitoring)\z/;
        s/^\s+//;
    }
    else {
        if (/^@@/) {
            ($routine) = /@@ sub (\w+)/;
            next;
        }
        next unless defined $routine && s/^[+ ]\s*//;
    }
    chomp;
    if (   $full
        && $routine eq 'uploadData'
        && /^\@Cmd = \(\@Cmd, "-F ([a-z_]+(?:=1)?)"\);$/ )
    {
        push @flags, $1;
        next;
    }
    if (/--form-string/) {
        push @{ $text{$routine} }, $_;
    }
    elsif ( /(?:-F\b|--form\b)/ || /\$UploadPath/ ) {
        push @file, "$routine $_";
    }
}
close $fh or die "close $input: $!";
if ($full) {
    is_deeply(
        \@flags,
        [
            qw(debug=1 docker=1 appimage=1 snap=1 flatpak=1 from_gui monitoring=1 bsd=1)
        ],
        'only the reviewed constant flags use the short form'
    );
}

sub quoted_field ( $name, $value ) {
    return
      qq{\@Cmd = (\@Cmd, "--form-string", "$name=".shellSingleQuote($value));};
}

is_deeply(
    \%text,
    {
        generateGroup => [
            q{"--form-string", "get=group",},
            q{"--form-string", "email=".$Opt{"Email"},},
            q{"--form-string", "tool_ver=".$TOOL_VERSION,}
        ],
        remindGroup => [q{"--form-string", "hwaddr=".$Sys{"HWaddr"},}],
        uploadData  => [
            quoted_field( 'hwaddr',   '$HWaddr' ),
            quoted_field( 'id',       '$Opt{"PC_Name"}' ),
            quoted_field( 'group',    '$Opt{"Group"}' ),
            quoted_field( 'tool_ver', '$TOOL_VERSION' ),
            quoted_field( 'tool_rel', '$TOOL_RELEASE' ),
            quoted_field( 'salt',     '$Salt' )
        ],
        setupMonitoring => [
            quoted_field( 'group',      '$Opt{"Group"}' ),
            quoted_field( 'hwaddr',     '$Sys{"HWaddr"}' ),
            quoted_field( 'enable',     'defined($Enable) ? $Enable : ""' ),
            quoted_field( 'salt',       '$Salt' ),
            quoted_field( 'init_probe', '$RecentProbe' )
        ]
    },
    'all text fields keep their literal curl arguments and value sources'
);

my $archive = <<'ARCHIVE';
uploadData my $UploadPath = $Pkg;
uploadData $UploadPath =~ s/([\\"])/\\$1/g;
uploadData @Cmd = (@Cmd, "-F", shellSingleQuote('file=@"'.$UploadPath.'"'));
ARCHIVE
is( join( "\n", @file ) . "\n",
    $archive, 'only the escaped archive uses file syntax' );
done_testing;
