(* Random -- random number generator *)
signature Random =
sig
type generator

val newgenseed : int -> generator
val newgen     : unit -> generator
val random     : generator -> real
val range      : int * int -> generator -> int
end
(* 
   [generator] is the type of random number generators, here the
   linear congruential generators from Paulson 1991, 1996.

   [newgenseed seed] returns a random number generator with the given seed.

   [newgen ()] returns a random number generator, taking the seed from
   the system clock.

   [random gen] returns a random number in the interval [0..1).

   [range (min, max) gen] returns an integral random number in the
   range [min, max).  Raises Fail if min > max.

*)
