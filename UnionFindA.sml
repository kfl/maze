local

    infix 9 sub
    val op sub = Array.sub

    infix <-
    fun (a, i) <- e = Array.update(a,i,e) 
in

    datatype base_set = BS of {idents : int Array.array, 
			       ranks : int Array.array}

    fun base n = BS {idents = Array.tabulate(n, fn x => x),
		     ranks  = Array.array(n, 1)}

    fun findRoot (bs as BS {idents, ...}) i =
	let 
	    fun find i =
		let val j = idents sub i
		in  if i = j then i
		    else find j
		end

	    val r = find i

	    fun update j =
		let val j = idents sub i
		in  if j = r then () 
		    else (Array.update(idents, i, r);
			  update j)
		end
	in  update i;
	    r
	end

    fun findRoot (bs as BS {idents, ...}) i =
	let val j = idents sub i
	in  if i = j then i
	    else let val r = findRoot bs j
		 in  Array.update(idents, i, r);
		     r
		 end
	end

(*
    fun findRoot (bs as BS {idents, ...}) i =
	let val j = idents sub i
	in  if i = j then i
	    else findRoot bs j
	end
*)
    fun rank (bs as BS {ranks, ...}) id = ranks sub (findRoot bs id)

    fun equal bs (i, j) = findRoot bs i = findRoot bs j

    fun union (bs as BS {idents, ranks}) i j =
	let val ri = findRoot bs i
	    val rj = findRoot bs j
	    val ni = ranks sub ri
	    val nj = ranks sub rj
	    val n  = ni + nj
	    fun setRoot r1 r2 = (Array.update(idents, r2, r1);
				 Array.update(ranks,  r1, n))
	in  if ni < nj then setRoot rj ri
	    else            setRoot ri rj
	end

(*	let val i = ref p
	in  
	    while !i <> idents sub !i do
		(let val j = ref p
		in
		    while !i <> idents sub !j do
			(
		end
*)	



end

fun obs (BS{idents,...}) = 
    (Array.app (fn i => print(Int.toString i ^ ", ")) idents;
     print "\n")

val samp = [(3,4), (4,9), (8,0), (2,3), (5,6), (2,9), (5,9), (7,3), (4,8),
	    (5,6), (0,2), (6,1)]

fun connect set (p,q) =
    if equal set (p, q) then ()
    else ((*p print ["(",Int.toString p, ", ",Int.toString q,")\n"];*)
	  union set p q)
    
fun conn n conns =
    let val set = base n
    in  List.app (connect set) conns(*;
	obs set*)
    end

fun maketest n =
    let val gen = Random.newgenseed 4223.0
        val ls1 = Random.rangelist(0,n-1) (n,gen)
	val ls2 = Random.rangelist(0,n-1) (n,gen)
	val ls  = ListPair.zip(ls1, ls2)
	val _   = Mosml.time (conn n) ls
    in  ()
    end


(*
val bs = base 10
fun con p = (connect bs p; obs bs);
con(3, 4);
con(4, 9);
con(8, 0);
con(2, 3);
con(5, 6);
con(2, 9);
con(5, 9);
con(7, 3);
con(4, 8);
con(5,6);
on(0,2);
con(6, 1);

val bs = base 10
fun con p = (connect bs p; obs bs);
con(0, 1);
con(2, 3);
con(4, 5);
con(6, 7);
con(8, 9);
con(2, 0);
con(6, 4);
con(0, 4);
con(8, 4);
*)











