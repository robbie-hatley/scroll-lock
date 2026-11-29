#!/usr/bin/env perl
# Program name:  "Aleatoric"
# File name:     "aleatoric.pl"
# Description:   Generates a series of random musical notes or chords.
#                Does not self-terminate.
#                To terminate, type "Ctrl-C" (or, if started with &, kill job or kill process).
use v5.16;
use utf8::all;
use Term::ReadKey;

# What number of childs shall be singing?
my $nc = @ARGV && $ARGV[0] =~ m/^--nc=([2-9])$/ ? $1 : 1;

# Create 8 octaves of 12-TET pitches from C0 through C8:
my @pits = ();
for (0..108) {
   push @pits, 16.35160*2.0**($_/12);
}
my ($C0, $C1, $C2, $C3, $C4, $C5, $C6, $C7, $C8, $C9) = (0, 12, 24, 36, 48, 60, 72, 84, 96, 108);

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

# Create childs:
my @childs;

# Prepare to deactivate childs if receiving the appropriate signal:
$SIG{INT}  = sub { kill 'TERM', @childs; exit; };
$SIG{TERM} = sub { kill 'TERM', @childs; exit; };

# Activate childs:
for my $voice (1..$nc) {
   # Activate a child:
   my $pid = fork();
   die "fork failed: $!" unless defined $pid;

   # CHILD:
   if (0 == $pid) {
      # Make sure the childs don't inherit identical
      # pseudo-random-number-generator states:
      srand(time ^ $$ ^ $voice);
      # Let aleatoric music commence, to ∞ and beyond!
      while (1) {
         # Child sings an 8-bar phrase:
         for my $dur (@durs) {
            my $p = $pits[$bot+int(rand($top+1))]; # Random pitch.
            my $d = 1800/2**$dur;                  # Non-random duration.
            system("abeep -f $p -l $d");           # Make sound.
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
