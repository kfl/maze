(*
use "UnionFind.sml"; load"Random";
use "UnionFind1.sml"; load"Random";
use "UnionFind2.sml"; load"Random";
use "UnionFind3.sml"; load"Random";
use "UnionFind4.sml"; load"Random";

*)
 val s2 = set 1;
 val s1 = set 1;
 union s1 s2;
 equal(s1,s2);
 (s1,s2);

fun tab (n, f) = 
    let fun loop i acc = if i < n then loop (i+1) (f i :: acc) 
			 else acc 
    in  if n<0 then raise Size else rev(loop 0 []) 
    end

fun bench n = 
    let val l = List.tabulate(n, fn _ => set 1) 
    in Mosml.time (foldl (fn(s1,s2) => (union s1 s2 ; s2)) (set 1)) l 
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
    let val sets = Vector.tabulate(n,fn _ => set 1)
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
