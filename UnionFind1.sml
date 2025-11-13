structure UnionFind1 =
struct
    datatype ptr = NIL
                 | PTR of pair
    withtype pair = (int ref * ptr ref) ref

    type set = pair

    fun set () = ref(ref 1, ref NIL)

    fun findRoot (r as ref (_, ref NIL)) = r
      | findRoot s =
        let
            fun find (r as ref (_, ref NIL))    = r
              | find (     ref (_, ref(PTR s))) = find s

            val root = find s

            fun update (p as ref (_, r as ref(PTR next))) =
                    if next <> root then (r := PTR root; update next)
                    else ()
              | update _ = ()
        in  update s;
            root
        end

    fun equal(s1, s2) = !(findRoot s1) = !(findRoot s2)

    fun size s =
            case findRoot s of
                ref(ref n, ref NIL) => n
              | _ => raise Fail"Somthing impossible has happened in UnionFind.size"


    fun setRoot n r1 r2 =
            let val (n2, p2) = !r2
                val (n1, p1) = !r1
            in  (p2 := PTR r1;
                 n1 := n)
            end

    fun union s1 s2 =
            let val r1 = findRoot s1
                val r2 = findRoot s2
            in if r1 = r2 then ()
               else let val n1 = size r1
                        val n2 = size r2
                        val n = n1 + n2
                    in if n1 > n2 then setRoot n r1 r2
                       else setRoot n r2 r1
                    end
            end
end
