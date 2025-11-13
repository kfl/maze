structure UnionFind :> UnionFind =
struct
   datatype cell =
            NULL
          | PTR of set
   withtype set = (int ref * cell ref)

   fun findRoot (r as (_, ref NULL)) = r
     | findRoot       (_, ptr as ref(PTR next)) =
       let val r = findRoot next
       in  ptr := PTR r;
           r
       end

   fun size s =
       case findRoot s of
           (ref n, ref NULL) => n
         | _ => raise Fail"Somthing impossible has happened in UnionFind.size"

   fun setRoot n (r as (r1, _)) (_, r2) =
       (r2  := PTR r;
        r1  := n)

   type set = set

   fun set nelems = (ref nelems, ref NULL)

   fun equal (s1, s2) = findRoot s1 = findRoot s2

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
