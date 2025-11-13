signature UnionFindA =
sig
    type base_set
    val base  : int -> base_set
    val union : base_set -> int -> int -> unit
    val equal : base_set -> int * int -> bool
end
