type 's state_trans = 's -> 's

infix >>=
fun st >>= f = fn s => let val s = st s
		       in  f s
		       end 

(*
fun addRec r db =  (r+db > 0, r + db)
fun delRec r db =  (r-db > 0, r - db)

val newDB = addRec 1  >>= (fn b1 =>
            addRec ~1 >>= (fn b2 =>
	    addRec 1  >>= (fn b3 =>
	    returnST (b1 andalso b2 andalso b3))))
*)
(*
fun plower pp = pp "_"
fun pleft pp = pp "|"
fun pspace pp = pp "_"
fun pnewline pp = pp "\n"

infix isIn
val op isIn = Simpset.isIn

fun return x = x

fun printCell (cell as (_,_,ws)) = 
    if Simpset.WEST isIn ws then pleft else return >>=
    (if Simpset.SOUTH isIn ws then plower else pspace)
    
fun foldL f init [] = init
  | foldL f init (x :: xs) = foldL f (f x init) xs
 
fun printRow ls st = foldL printCell st ls >>= pnewline
*)




