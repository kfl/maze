local
in
    datatype cell =
	ROOT of int
      | PTR  of set
    withtype set = cell ref

    fun set () = ref(ROOT 1)

    fun findRoot (r as ref(ROOT _))     = r
      | findRoot (ptr as ref(PTR next)) =
	let val r = findRoot next
	in  ptr := PTR r;
	    r
	end	

    fun equal (p1, p2) = findRoot p1 = findRoot p2

    fun root (ref(ROOT n)) = n
      | root _ =  
	raise Fail"Somthing impossible has happened in UnionFind.root"

    fun union s1 s2 =
	let val r1 = findRoot s1
	    val r2 = findRoot s2
	in  if r1 = r2 then ()
	    else let val n1 = root r1
		     val n2 = root r2
		 in  
		     if n1 = n2 then
			 (r1 := ROOT(n1+1);
			  r2 := PTR r1)
		     else if n1 < n2 then r1 := PTR r2
			  else            r2 := PTR r1
		 end
	end

    fun rank s = root(findRoot s)

    fun setRoot n r1 r2 = 
	(r2 := PTR r1;
	 r1 := ROOT n)

    fun union s1 s2 =
	let val r1 = findRoot s1
	    val r2 = findRoot s2
	in if r1 = r2 then ()
	   else let val n1 = root r1
		    val n2 = root r2
		    val n = n1 + n2
		in  if n1 > n2 then setRoot n r1 r2
		    else setRoot n r2 r1
		end
	end


end

 val s2 = set ();
 val s1 = set ();
 union s1 s2;
 equal(s1,s2);
 (s1,s2);

fun tab (n, f) = 
    let fun loop i acc = if i < n then loop (i+1) (f i :: acc) 
			 else acc 
    in  if n<0 then raise Size else rev(loop 0 []) 
    end

fun bench n = 
    let val l = tab(n, fn _ => set ()) 
    in Mosml.time (foldl (fn(s1,s2) => (union s1 s2 ; s2)) (set ())) l 
    end;

val samp = [(3,4), (4,9), (8,0), (2,3), (5,6), (2,9), (5,9), (7,3), (4,8),
	    (5,6), (0,2), (6,1)]

fun connect sets (p,q) =
    let val sub = Vector.sub
	infix 9 sub
	val sp = sets sub p
	val sq = sets sub q
    in  if equal(sp, sq) then ()
	else 
	    ((*app print ["(",Int.toString p, ", ",Int.toString q,")\n"];*)
	     union sp sq)
    end
	

fun conn n conns =
    let val sets = Vector.tabulate(n,fn _ => set ())
    in  List.app (connect sets) conns;
	sets
    end

fun maketest n =
    let val gen = Random.newgenseed 4223.0
        val ls1 = Random.rangelist(0,n-1) (n,gen)
	val ls2 = Random.rangelist(0,n-1) (n,gen)
	val ls  = ListPair.zip(ls1, ls2)
	val _   = Mosml.time (conn n) ls
    in  ()
    end

fun connect' sets (pair as (p,q), acc) =
    let val sub = Vector.sub
	infix 9 sub
	val sp = sets sub p
	val sq = sets sub q
    in  if equal(sp, sq) then acc
	else (union sp sq;
	      pair :: acc)
    end
	

fun conn' n conns =
    let val sets = Vector.tabulate(n,fn _ => set ())
    in  List.foldl (connect' sets) [] conns	
    end



(*#[  (ref 2, ref(PTR(ref 10, ref NULL))), 
    (ref 1, ref(PTR(ref 10, ref NULL))), 
    (ref 1, ref(PTR(ref 10, ref NULL))), 
    (ref 1, ref(PTR(ref 10, ref NULL))),
    (ref 10, ref NULL), 
    (ref 1, ref(PTR(ref 10, ref NULL))),
    (ref 2, ref(PTR(ref 10, ref NULL))), 
    (ref 1, ref(PTR(ref 10, ref NULL))),
    (ref 1, ref(PTR(ref 2, ref(PTR(ref 10, ref NULL))))),
    (ref 1, ref(PTR(ref 10, ref NULL)))]

con(3, 4);
con(4, 9);
con(8, 0);
con(2, 3);
con(5, 6);
con(5, 9);
con(7, 3);
con(4, 8);
con(6, 1);
*)
