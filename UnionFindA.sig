signature UnionFindA =
sig
    type base_set 
    type ident = int
    val base      : int -> base_set
    val rank      : base_set -> ident -> int
    val union     : base_set -> ident -> ident -> unit
    val equal     : base_set -> ident * ident -> bool	
end
