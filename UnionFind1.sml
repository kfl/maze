local
in
    datatype ptr =
	NIL
      | PTR of pair
    withtype pair = (int ref * ptr ref) ref

    fun set n = ref(ref 1, ref NIL)

    fun findRoot (r as ref (_, ref NIL)) = r
      | findRoot s =
	let
	    fun find (ref (r as (_, ref NIL)))    = r
	      | find (     ref (_, ref(PTR s))) = find s

	    val r = find s

	    fun update (s as ref (_, ref(PTR next))) =
		if !next <> r then (s := r; update next)
		else ()
	      | update _ = ()
	in  update s;
	    s	    
	end

    fun equal(s1, s2) = !(findRoot s1) = !(findRoot s2)
    
    fun size s =
	case findRoot s of
	    ref(ref n, ref NIL) => n
	  | _ => raise Fail"Somthing impossible has happened in UnionFind.size"


    fun setRoot n r1 r2 = 
	(r2 := !r1;
	 #1(!r1) := n)

    fun union s1 s2 =
	let val r1 = findRoot s1
	    val r2 = findRoot s2
	    val n1 = size r1
	    val n2 = size r2
	    val n = n1 + n2
	in if n1 > n2 then setRoot n r1 r2
	   else setRoot n r2 r1
	end
	   



end
