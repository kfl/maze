signature Simpset =
sig
    eqtype t
    eqtype elem

    val empty  : t
    val full   : t
    val add    : t * elem -> t
    val isIn   : elem * t -> bool
    val remove : t * elem -> t
    
    val NORTH : elem
    val EAST  : elem
    val SOUTH : elem
    val WEST  : elem

    val NORTH_EAST : elem
    val SOUTH_EAST : elem
    val SOUTH_WEST : elem
    val NORTH_WEST : elem

end
