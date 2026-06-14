#!/usr/bin/perl
use strict;
use warnings;

my $NAME_PAD = 125;
my $TYPE_PAD = 11;

open(my $fh, "<", "disassembled/AndroidManifest.xml")
    or die "Unable to read Android manifest\n$!\n";

my @activity;
my @service;
my @receiver;
my @provider;

while (my $line = <$fh>) {
    next if $line !~ /<(activity|service|receiver|provider)/i;
    next if $line =~ /^\s*<\/(activity|service|receiver|provider)>\s*$/i;

    my ($componentType)   = $line =~ /<(activity|service|receiver|provider)/i;
    my ($componentName)   = $line =~ /:name="([^"]+)"/;
    my ($exportedRaw)     = $line =~ /exported="([^"]+)"/;
    my $componentExported = (defined($exportedRaw) && $exportedRaw =~ /true/i) ? 'Yes' : 'No';

    $componentName //= '';

    my $entry = [ $componentName, $componentExported ];

    if    (lc($componentType) eq 'activity') { push @activity, $entry }
    elsif (lc($componentType) eq 'service')  { push @service,  $entry }
    elsif (lc($componentType) eq 'receiver') { push @receiver, $entry }
    elsif (lc($componentType) eq 'provider') { push @provider, $entry }
}
close($fh);

print <<'HEADER';
.{androidappuc} Activities, Services, Receivers, and Providers
[[appendix-mobile-android-static-components-table]]
[cols="31,5,5"]
|===
| Name                                                                 | Type        | Exported

HEADER

my @groups = (
    [ 'Activity', \@activity ],
    [ 'Service',  \@service  ],
    [ 'Receiver', \@receiver ],
    [ 'Provider', \@provider ],
);

for my $group (@groups) {
    my ($type_label, $entries) = @$group;
    my $type_padded = sprintf("%-${TYPE_PAD}s", $type_label);
    for my $entry (@$entries) {
        my ($name, $exported) = @$entry;
        my $name_padded = sprintf("%-${NAME_PAD}s", $name);
        if ($exported eq 'Yes') {
            print "| $name_padded | $type_padded s| Yes\n";
        } else {
            print "| $name_padded | $type_padded  | No\n";
        }
    }
}

print "|===\n";





print <<'HEADER';
.Exported Activities, Services, Receivers, and Providers
[[methodology-mobile-android-static-components-table]]
[cols="31,5"]
|===
| Name                                                                                                                               | Type

HEADER

my @groups = (
    [ 'Activity', \@activity ],
    [ 'Service',  \@service  ],
    [ 'Receiver', \@receiver ],
    [ 'Provider', \@provider ],
);

for my $group (@groups) {
    my ($type_label, $entries) = @$group;
    my $type_padded = sprintf("%-${TYPE_PAD}s", $type_label);
    for my $entry (@$entries) {
        my ($name, $exported) = @$entry;
        my $name_padded = sprintf("%-${NAME_PAD}s", $name);
        if ($exported eq 'Yes') {
            print "| $name_padded | $type_label\n";
        }
    }
}

print "|===\n";

















