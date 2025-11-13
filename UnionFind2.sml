structure UnionFind2 =
struct
    datatype cell =
        ROOT of int ref
      | PTR of set
    withtype set = cell ref

    type set = set

    fun set nelems = ref(ROOT(ref nelems))

    fun findRoot (r as ref(ROOT _)) = r
      | findRoot s =
        let
            fun find (r as ref(ROOT _)) = r
              | find (     ref(PTR s))  = find s

            val r = find s

            fun update (ptr as ref(PTR next)) =
                if next <> r then (ptr := PTR r; update next)
                else ()
              | update _ = ()
        in  update s;
            r
        end

    fun equal (s1, s2) = findRoot s1 = findRoot s2

    fun size s =
        case findRoot s of
            ref(ROOT(ref n)) => n
          | _ => raise Fail"Somthing impossible has happened in UnionFind.size"


    fun setRoot n r1 r2 =
        (r2  := PTR r1;
         case !r1 of
             ROOT nr => nr := n
           | _ => raise Fail"Somthing impossible has happened in UnionFind")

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
