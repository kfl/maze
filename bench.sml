(* Unified benchmark program *)
(* Usage: bench <implementation> <n> *)

(* Functor for benchmarking set-based union-find implementations *)
functor BenchSetBased(UF : sig
                          type set
                          val set   : unit -> set
                          val union : set -> set -> unit
                          val equal : set * set -> bool
                      end
                     ) =
struct
    fun run n =
        let val gen = Random.newgenseed 4223.0
            val ls1 = Random.rangelist(0,n-1) (n,gen)
            val ls2 = Random.rangelist(0,n-1) (n,gen)
            val ls  = ListPair.zip(ls1, ls2)

            fun connect sets (p,q) =
                let val sub = Vector.sub
                    infix 9 sub
                    val sp = sets sub p
                    val sq = sets sub q
                in  UF.union sp sq
                end

            fun conn n conns =
                let val sets = Vector.tabulate(n, fn _ => UF.set())
                in  List.app (connect sets) conns;
                    sets
                end

            (* Verify correctness *)
            fun verify sets [] = true
              | verify sets ((p,q)::rest) =
                let val sp = Vector.sub(sets, p)
                    val sq = Vector.sub(sets, q)
                in if UF.equal(sp, sq) then verify sets rest
                   else (print ("ERROR: " ^ Int.toString p ^ " and " ^
                                Int.toString q ^ " should be connected but aren't!\n");
                         false)
                end

            val (sets, correct) = Mosml.time (fn () =>
                let val sets = conn n ls
                in (sets, verify sets ls)
                end) ()
        in  if correct then
                print ("Successfully benchmarked " ^ Int.toString n ^
                       " union operations with " ^ Int.toString n ^ " sets\n")
            else raise Fail "Union-find correctness test failed!"
        end
end

(* Instantiate benchmarks for set-based implementations *)
structure BenchUF = BenchSetBased(UnionFind)
structure BenchUF1 = BenchSetBased(UnionFind1)
structure BenchUF2 = BenchSetBased(UnionFind2)
structure BenchUF3 = BenchSetBased(UnionFind3)
structure BenchUF4 = BenchSetBased(UnionFind4)

(* Functor for benchmarking array-based union-find implementations *)
functor BenchArrayBased(UF : sig
                            type base_set
                            val base  : int -> base_set
                            val union : base_set -> int -> int -> unit
                            val equal : base_set -> int * int -> bool
                        end
                       ) =
struct
    fun run n =
        let val gen = Random.newgenseed 4223.0
            val ls1 = Random.rangelist(0,n-1) (n,gen)
            val ls2 = Random.rangelist(0,n-1) (n,gen)
            val ls  = ListPair.zip(ls1, ls2)

            fun conn n conns =
                let val bs = UF.base n
                    fun connect (p,q) = UF.union bs p q
                in  List.app connect conns;
                    bs
                end

            (* Verify correctness *)
            fun verify bs [] = true
              | verify bs ((p,q)::rest) =
                if UF.equal bs (p, q) then verify bs rest
                else (print ("ERROR: " ^ Int.toString p ^ " and " ^
                            Int.toString q ^ " should be connected but aren't!\n");
                     false)

            val (bs, correct) = Mosml.time (fn () =>
                let val bs = conn n ls
                in (bs, verify bs ls)
                end) ()
        in  if correct then
                print ("Successfully benchmarked " ^ Int.toString n ^
                       " union operations with " ^ Int.toString n ^ " sets\n")
            else raise Fail "Union-find correctness test failed!"
        end
end

(* Instantiate benchmark for array-based implementation *)
structure BenchUFA = BenchArrayBased(UnionFindA)

(* Main function *)
fun main () =
    let val (implName, n) =
            case CommandLine.arguments() of
                [impl, nstr] =>
                    (case Int.fromString nstr of
                        SOME n => (impl, n)
                      | NONE => (print "Error: invalid number\n";
                                OS.Process.exit OS.Process.failure))
              | _ => (print "Usage: bench <implementation> <n>\n";
                      print "Implementations: UnionFind, UnionFind1, UnionFind2, UnionFind3, UnionFind4, UnionFindA\n";
                      OS.Process.exit OS.Process.failure)
    in
        case implName of
            "UnionFind" => BenchUF.run n
          | "UnionFind1" => BenchUF1.run n
          | "UnionFind2" => BenchUF2.run n
          | "UnionFind3" => BenchUF3.run n
          | "UnionFind4" => BenchUF4.run n
          | "UnionFindA" => BenchUFA.run n
          | _ => (print ("Error: unknown implementation '" ^ implName ^ "'\n");
                  print "Available implementations: UnionFind, UnionFind1, UnionFind2, UnionFind3, UnionFind4, UnionFindA\n";
                  OS.Process.exit OS.Process.failure)
    end

(* Run main *)
val _ = main ()
