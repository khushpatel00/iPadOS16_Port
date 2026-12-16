#!/usr/bin/perl
# Minimal availability.pl for XNU build

use strict;
use warnings;

my $platform = shift || '';

if ($platform eq '--ios') {
    # Return iOS versions without tertiary release numbers (those get skipped)
    print "15.0\n";
    print "15.1\n";
    print "15.2\n";
    print "15.3\n";
    print "15.4\n";
    print "15.5\n";
    print "15.6\n";
    print "15.7\n";
    print "15.8\n";
    print "16.0\n";
    print "16.1\n";
    print "16.2\n";
    print "16.3\n";
    print "16.4\n";
    print "16.5\n";
    print "16.6\n";
    print "16.7\n";
    print "17.0\n";
    print "17.1\n";
    print "17.2\n";
    print "17.3\n";
    print "17.4\n";
    print "17.5\n";
    print "17.6\n";
    print "18.0\n";
} elsif ($platform eq '--macosx') {
    # Return macOS versions
    print "10.15\n";
    print "11.0\n";
    print "11.1\n";
    print "11.2\n";
    print "11.3\n";
    print "11.4\n";
    print "11.5\n";
    print "11.6\n";
    print "11.7\n";
    print "12.0\n";
    print "12.1\n";
    print "12.2\n";
    print "12.3\n";
    print "12.4\n";
    print "12.5\n";
    print "12.6\n";
    print "13.0\n";
    print "13.1\n";
    print "13.2\n";
    print "13.3\n";
    print "13.4\n";
    print "13.5\n";
    print "13.6\n";
    print "14.0\n";
    print "14.1\n";
    print "14.2\n";
    print "14.3\n";
    print "14.4\n";
    print "14.5\n";
    print "15.0\n";
    print "15.1\n";
    print "15.2\n";
} else {
    print "Usage: $0 [--ios|--macosx]\n";
    exit 1;
}