signature UnionFind =
sig
    type set 
    val set       : int -> set
    val singelton : unit -> set
    val size      : set -> int
    val union     : set -> set -> unit
    val equal     : set * set -> bool	
end
