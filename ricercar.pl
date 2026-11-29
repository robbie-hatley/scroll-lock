#!/usr/bin/env perl
# Program name:  "Aleatoric Ricercar"
# File name:     "ricercar.pl"
# Description:   Generates a series of random musical chords.
#                Does not self-terminate.
#                To terminate, type "Ctrl-C" (or, if started with &, kill job or kill process).
use v5.16;
use utf8::all;
use Term::ReadKey;

# What number of childs shall be singing?
my $nc = @ARGV && $ARGV[0] =~ m/^--nc=([1-9])$/ ? $1 : 2;

# Create 8 octaves of 12-TET pitches from C0 through C8:
my @pits = ();
for (0..108) {
   push @pits, 16.35160*2.0**($_/12);
}

my ($C7, $C8, $C9) = (84, 96, 108);

my ($C0, $D0, $E0, $F0, $G0, $A0, $B0) = ( 0,  2,  4,  5,  7,  9, 11);
my ($C1, $D1, $E1, $F1, $G1, $A1, $B1) = (12, 14, 16, 17, 19, 21, 23);
my ($C2, $D2, $E2, $F2, $G2, $A2, $B2) = (24, 26, 28, 29, 31, 33, 35);
my ($C3, $D3, $E3, $F3, $G3, $A3, $B3) = (36, 38, 40, 41, 43, 45, 47);
my ($C4, $D4, $E4, $F4, $G4, $A4, $B4) = (48, 50, 52, 53, 55, 57, 59);
my ($C5, $D5, $E5, $F5, $G5, $A5, $B5) = (60, 62, 64, 65, 67, 69, 71);
my ($C6, $D6, $E6, $F6, $G6, $A6, $B6) = (72, 74, 76, 77, 79, 81, 83);

# What range we want to actually USE?
my $bot = $C0;
my $top = $C9;

# Create a 4/4 moderato 8-bar sequence of duration fractions:
my @durs =
(
   2,     2,     2,     3,3,
   3,3,   3,3,   2,     2,
   2,     2,     2,     3,3,
   2,     2,     1,
   3,3,   3,3,   2,     2,
   3,3,   3,3,   2,     2,
   2,     3,3,   3,4,4, 3,3,
   2,     2,     1,
);
my $n = scalar @durs;

# Create pitch numbers for 4 voices:
my @voices =
(
   [$C2, $C2, $C2, $C2, $D2, $E2, $D2, $C2, $D2, $C2, $G1],
   [$C3, $G3, $E3, $D3, $B2, $C3, $D3, $C3, $B2, $C3, $G2],
   [$E4, $D4, $C4, $G4, $A5, $G4, $F4, $E4, $D4, $C4, $D4],
   [$G4, $E4, $C5, $B4, $A4, $G4, $C5, $C5, $D5, $E5, $D5],
);

# Create childs:
my @childs;

# Prepare to deactivate childs if receiving the appropriate signal:
$SIG{INT}  = sub { kill 'TERM', @childs; exit; };
$SIG{TERM} = sub { kill 'TERM', @childs; exit; };

# Activate childs:
for my $voice (0..3) {
   # Activate a child:
   my $pid = fork();
   die "fork failed: $!" unless defined $pid;

   # CHILD:
   if (0 == $pid) {
      while (1) {
         for ( my $i = 0 ; $i < 11 ; ++$i ) {
            my $p = $pits[$voices[$voice]->[$i]];
            my $d = 1900/2**$durs[$i];
            system("abeep -f $p -l $d");
         }
      }
   }
   # PARENT:
   push @childs, $pid;
   # Loop back to top and activate more childs.
}

# After activating childs, parent waits for user to type unbuffered "Q" to Quit:
ReadMode 'cbreak';
say "Press Q to quit.";
while (1) {
   my $key = ReadKey(0);
   last if 'q' eq lc($key);
}
ReadMode 'restore';

# Deactivate all childs:
kill 'TERM', @childs;
waitpid($_, 0) for @childs;

# Announce end of concert:
say "The ricercar is ended. Go in peace.";
