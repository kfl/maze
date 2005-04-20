structure Array2 :> ARRAY2 =
struct

  local open Int General in

  type 'a array = 
  { rows : int, cols : int, a : 'a Array.array }

  type 'a region = {base : 'a array, row : int, col : int, nrows
     : int option, ncols : int option} 
  datatype traversal
       = RowMajor
       | ColMajor

  fun array (r,c,v) = { rows = r, cols = c, a = Array.array(r*c,v) }

  fun sub ({ rows, cols, a }, i, j) = 
    if j >= cols orelse j < 0 
    then raise Subscript else Array.sub(a, i*cols + j)

  fun update ({ rows, cols, a }, i, j, v) =
    if j >= cols orelse j < 0
    then raise Subscript else Array.update(a, i*cols + j, v)

  fun tabulate trav (r,c,f) = 
      let val i = Prim.ref 0
	  val j = Prim.ref 0
	  val updateIndex =
	      case trav of
		  RowMajor => (fn () =>
				  if !j < c then j := !j + 1
				  else ( j := 0
				       ; i := !i + 1
				       )
			      )
		| ColMajor => (fn () =>
				  if !i < r then i := !i + 1
				  else ( i := 0
				       ; j := !j + 1
				       )
			      )
	  fun makeElem k =
	      f(!i, !j)
	      before updateIndex()
              
      in  {a = Array.tabulate (r*c, makeElem), rows = r, cols = c}
      end
 
  fun fromList [] = { rows = 0, cols = 0, a = Array.fromList [] }
    | fromList l =
      { rows = List.length l, cols = List.length (List.hd l), 
        a = Array.fromList (List.concat l) }
  
  fun dimensions { rows, cols, a} = (rows,cols)
  fun nCols { rows, cols, a} = cols
  fun nRows { rows, cols, a} = rows

  fun row ({rows, cols, a}, r) = 
      ArraySlice.vector (ArraySlice.slice(a, r * cols, SOME cols))

  fun column ({rows, cols, a}, c) = 
      Vector.tabulate(rows, fn i => Array.sub(a,  i*cols + c))

  fun foldi trav f b {base = {a, rows, cols}, row, col, nrows, ncols } =
      let val r = case nrows of
		      NONE    => rows - 1
		    | SOME nr => row + nr
	  val c = case ncols of
		      NONE    => cols - 1
		    | SOME nc => col + nc
	  val updateIndex =
	      case trav of
		  RowMajor => (fn (i, j) => if j < c then (i, j + 1)
					    else (i + 1, col)
			      )
		| ColMajor => (fn (i, j) => if i < r then (i + 1, j)
					    else (row, j + 1)
			      )
	  val n = 
	      Option.getOpt(nrows, rows-row) * Option.getOpt(ncols, cols-col)
	  fun loop k i j acc = 
	      if k < n then 
		  let val acc = f(i, j, Array.sub(a, i*cols + j), acc)
		      val (i, j) = updateIndex(i, j)
		  in  loop (k+1) i j acc
		  end
	      else acc
      in  loop 0 row col b
      end

  fun appi trav f =
      foldi trav (fn (i, j, a, _) => f (i, j, a)) ()
  end
end