signature UnionFind =
sig
    type set
    val set   : int -> set
    val union : set -> set -> unit
    val equal : set * set -> bool
end
