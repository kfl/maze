signature uf =
sig
    type set 
    val set   : unit -> set
    val card  : set -> int
    val union : set -> set -> unit
    val equal : set * set -> bool	
end

(* 
    Tarjan's amortised union-find data structure.  This data structure
    implements disjoint sets of elements.

    [set()] constructs a new empty set.

    [card s] returns the cardinality of s.

    [union s1 s2] unions the two sets; s1 and s2 are now considered to
    be the same set by equal.

    [equal(s1, s2)] returns true if s1 and s2 are considered to be the
    same set.
*)
