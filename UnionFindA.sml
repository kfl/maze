structure UnionFindA :> UnionFindA =
struct
    local
        infix 9 sub
        val op sub = Array.sub
    in
        datatype base_set = BS of {idents : int Array.array,
                                   ranks : int Array.array}

        fun base n = BS {idents = Array.tabulate(n, fn x => x),
                         ranks  = Array.array(n, 1)}

        fun findRoot (bs as BS {idents, ...}) i =
            let val j = idents sub i
            in  if i = j then i
                else let val r = findRoot bs j
                     in  Array.update(idents, i, r);
                         r
                     end
            end

        fun rank (bs as BS {ranks, ...}) id = ranks sub (findRoot bs id)

        fun equal bs (i, j) = findRoot bs i = findRoot bs j

        fun union (bs as BS {idents, ranks}) i j =
            let val ri = findRoot bs i
                val rj = findRoot bs j
            in  if ri = rj then ()
                else let val ni = ranks sub ri
                         val nj = ranks sub rj
                         val n  = ni + nj
                         fun setRoot r1 r2 = (Array.update(idents, r2, r1);
                                              Array.update(ranks,  r1, n))
                     in  if ni < nj then setRoot rj ri
                         else            setRoot ri rj
                     end
            end
    end
end











