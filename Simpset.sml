structure Simpset :> Simpset =
struct
    type t = Word8.word
    type elem = Word8.word

    val empty : t = Word8.fromInt ~1
    val full : t  = 0w0 

    val add = Word8.andb

    fun isIn (x as (w,_)) = w = Word8.orb x

    fun remove (t, w) = Word8.orb(t, Word8.notb w)

    fun mk i = Word8.notb(Word8.fromInt i)

    val NORTH      = mk 1
    val EAST       = mk 2
    val SOUTH      = mk 4
    val WEST       = mk 8
    val NORTH_EAST = mk 16
    val SOUTH_EAST = mk 32
    val SOUTH_WEST = mk 64
    val NORTH_WEST = mk 128
end
