(*    val _ = app load ["Random", "Array2", "uf","Simpset"];
*)
structure Maze =
struct

    type id      = int * int
    type walls   = Simpset.t ref
    type wall_id = Simpset.elem

    type cell = uf.set * id * walls

    type wall = cell * cell * wall_id

    type maze = cell Array2.array

    (* wall destructors *)
    fun owner    (c, _, _) = c
    fun neighbor (_, c, _) = c
    fun wid      (_, _, w) = w

    (* cell destructors *)
    fun reachable (s, _, _) = s
    fun id        (_, i, _) = i
    fun walls     (_, _, w) = w


    val obs = Array.app (fn n => print(Int.toString n^" "))

    local
	infix <- ?
	val op? = Array.sub
	fun (arr, i) <- v = Array.update(arr, i, v)
	fun rand n gen = Random.range(0, n) gen
    in
	fun permute arr gen =
	    let fun elem (i, ei) =
		    let val j  = rand i gen
			val ej = arr ? j
		    in  (arr, j) <- ei;
		        ej
		    end

	    in  ArraySlice.modifyi elem (ArraySlice.slice(arr, 1, NONE));
		arr
	    end
    end

    exception STOP

    (* knockDown : wall array -> int -> unit *)
    fun knockDown walls numcells =
	let fun prWall (wall as (ow, n, wall_id)) =
		let val (s1, _, ws) = ow
		    val (s2, _, _)  = n
		in
		    if uf.equal(s1, s2) then ()
		    else (uf.union s1 s2;
			  ws := Simpset.add(!ws, wall_id);
			  if uf.card s1 = numcells then raise STOP
			  else ())
		end
	in  Array.app prWall walls handle STOP => ()
	end

    (* make a new maze matrix, with all walls standing *)
    fun newMaze rows cols =
	let fun mkelem coord = (uf.set(), coord, ref Simpset.empty)
	    open Array2
	in  tabulate RowMajor (rows, cols, mkelem)
	end

    (* make an array of all the walls in a maze, extracted from a
     * fresh maze matrix *)
    fun wallArray maze =
	let open Array2
	    val botRow = nRows maze - 1
	    val inner = {base = maze, row = 0, col = 1,
			 nrows = SOME(nRows maze - 1), ncols = NONE}

	    fun leftCell r c = sub(maze, r, c - 1)
	    fun lowCell  r c = sub(maze, r+1, c)

	    fun sWall row col owner =
		(owner, lowCell row col, Simpset.SOUTH)
	    fun wWall row col owner =
		(owner, leftCell row col, Simpset.WEST)

	    fun inCell (row, col, cell, acc) =
		sWall row col cell :: wWall row col cell :: acc
		handle e => (print (Int.toString row^","^
				    Int.toString col^"\n"); raise e)

	    fun leftCell (row, cell as (_,_,ws), acc) =
		((*ws := Simpset.add(!ws, Simpset.WEST);*)
		 sWall row 0 cell :: acc)

	    fun botCell (col, cell as (_,_,ws), acc) =
		((*ws := Simpset.add(!ws, Simpset.SOUTH);*)
		 wWall botRow col cell :: acc)

	    (* First, we take all the inner cells *)
	    val walls = foldi RowMajor inCell [] inner
		handle e => (print "A\n"; raise e)

	    (* Then, we take the first column *)
	    val fstCol = VectorSlice.slice (column(maze,0), 0, SOME botRow)
	    val walls = VectorSlice.foldli leftCell walls fstCol

		handle e => (print "B\n"; raise e)
	    (* Finally, we take the bottom row *)
	    val lastRow = VectorSlice.slice (row(maze,botRow), 1, NONE)
	    val walls = VectorSlice.foldli botCell walls lastRow
		handle e => (print "C\n"; raise e)
	in  Array.fromList walls : wall Array.array
	end


    (* make : int -> int -> real option -> maze *)
    fun make rows cols seedo =
	let val gen = case seedo of
	                  NONE      => Random.newgen()
			| SOME seed => Random.newgenseed seed
	    val cells = newMaze rows cols
	    val walls = (*Mosml.time*) (permute (wallArray cells)) gen
	    val _     = knockDown walls (rows * cols)
	in  cells : maze
	end

    fun p pp = pp "_"
    fun pleft pp = pp "|"
    fun pspace pp = pp "_"
    fun pnewline pp = pp "\n"

    fun pUndersc () = print "_"
    fun pBar ()     = print "|"
    fun pSpace ()   = print " "
    fun pEndline () = print "|\n"
    fun pNewline () = print "\n"


    fun printMaze maze =
	let infix isIn
	    val op isIn = Simpset.isIn
	    val width = Array2.nCols maze
	    fun topLine 0 = pNewline()
	      | topLine n = (pUndersc() ; topLine(n-1))

	    fun printCell (_, col, (_,_,ref walls)) =
		(if Simpset.WEST isIn walls then pSpace() else pBar();
		 if Simpset.SOUTH isIn walls then pSpace() else pUndersc();
	         if col = width - 1 then pEndline() else ())

	    val full = {base = maze, row = 0, col = 0,
			nrows = NONE, ncols = NONE}
	in  topLine (2*width);
	    Array2.appi Array2.RowMajor printCell full
	end

    fun toList m = Array2.fold Array2.RowMajor (op ::) [] m


    fun dump m = let infix isIn
	         val op isIn = Simpset.isIn
	         val l = toList m
                 val i2s = Int.toString
                 fun plist xs = concat ["[", String.concatWith "," xs, "]"]

                 fun w2s walls = plist (List.concat (map (fn (w,s) => if w isIn walls then [s] else [])
                                                         [(Simpset.NORTH, "North"), (Simpset.SOUTH, "South"),
                                                          (Simpset.EAST, "East"), (Simpset.WEST, "West")]))

                 fun pelem (_, (x,y),ref walls) = concat ["((", i2s x, ",", i2s y,"), ", w2s walls, ")"]

             in plist (rev(map pelem l))
             end

    fun dumpHoles m =
        let infix isIn
	    val op isIn = Simpset.isIn
	    val l = toList m
            val i2s = Int.toString
            fun plist xs = concat ["[", String.concatWith "," xs, "]"]


            fun pelem (_, p as (x,y),ref walls) =
                List.concat [ if Simpset.WEST isIn walls then [(p,"West")] else []
                            , if Simpset.SOUTH isIn walls then [(p,"South")] else []
                            ]

            fun pr ((x,y), s) = concat ["((", i2s x, ",", i2s y,"), ", s, ")"]

        in plist (rev(map pr (List.concat (map pelem l))))
        end


end

(*fun doit n m = Mosml.time(fn s => ignore(make n m s)) NONE;
*)
