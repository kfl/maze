signature Wallset =
sig
    eqtype t
    eqtype wall_id

    val empty  : t
    val add    : t * wall_id -> t
    val isIn   : wall_id * t -> bool
(*    val remove : t -> wall_id -> t
*)    
    val NORTH : wall_id
    val EAST  : wall_id
    val SOUTH : wall_id
    val WEST  : wall_id

    val NORTH_EAST : wall_id
    val SOUTH_EAST : wall_id
    val SOUTH_WEST : wall_id
    val NORTH_WEST : wall_id

end
