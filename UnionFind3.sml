structure UnionFind3 =
struct
    datatype cell = ROOT of int
                  | PTR of set
    withtype set = cell ref ref

    type set = set

    fun set () = ref(ref(ROOT 1))

    fun findRoot (r as ref(ref(ROOT _))) = r
      | findRoot (ptr as ref(ref(PTR next))) =
            let val (r as ref root) = findRoot next
            in  ptr := root;
                r
            end

    fun root (ref(ref(ROOT n))) = n
      | root _ =
            raise Fail"Somthing impossible has happened in UnionFind.root"

    fun rank s = root(findRoot s)

    val size = rank

    fun equal (i, j) = !(findRoot i) = !(findRoot j)

    fun setRoot n r1 r2 =
            (!r2 := PTR r1;
             !r1 := ROOT n)

    fun union s1 s2 =
            let val r1 = findRoot s1
                val r2 = findRoot s2
            in if r1 = r2 orelse !r1 = !r2 then ()
               else let val n1 = root r1
                        val n2 = root r2
                        val n = n1 + n2
                    in if n1 > n2 then setRoot n r1 r2
                       else setRoot n r2 r1
                    end
            end
end
