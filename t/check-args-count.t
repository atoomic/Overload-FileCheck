#!/usr/bin/perl -w

use strict;
use warnings;

use Test2::Bundle::Extended;
use Test2::Tools::Explain;
use Test2::Plugin::NoWarnings;

use Overload::FileCheck qw{:all};

# The XS layer calls Overload::FileCheck::_check with exactly 2 arguments:
#   ($optype, $file)
# This test verifies that contract holds — the callback should never
# receive extra arguments from the XS dispatch.

my @arg_counts;

mock_file_check(
    '-e' => sub {
        my @all_args = @_;
        push @arg_counts, scalar @all_args;
        return CHECK_IS_TRUE;
    }
);

# Trigger -e on a regular path
-e "/tmp";

# Trigger -e on a non-existent path
-e "/does/not/exist";

unmock_file_check('-e');

is \@arg_counts, [ 1, 1 ],
    '_check callback receives exactly 1 argument (filename) per call';

done_testing;
