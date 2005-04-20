structure Random :> Random =
struct

    type generator = System.Random

    fun newgen () = System.Random()
	
    fun newgenseed (i:int) = System.Random(i)
	
    fun random (g : generator) = g.#NextDouble ()

    fun range (min, max) (g : generator) = g.#Next(min, max)

end


