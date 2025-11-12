(*structure testarray2 =
struct
*)
load"Marray2";
    val arr = Marray2.tabulate Marray2.RowMajor (3,3,fn x => x)

    val upperRight = {base = arr, row = 0, col = 1, 
		      nrows = SOME 2, ncols = NONE}

    val rm =
	Marray2.foldi Marray2.RowMajor (fn(i,j,e,acc)=>((i,j),e) :: acc) [] upperRight

    fun dup(x, acc) = (x, x) :: acc

    val rmResult = foldl dup [] [(0,1), (0,2), (1,1), (1,2)]

    val rmTest = rm = rmResult

    val cm =
	Marray2.foldi Marray2.ColMajor (fn(i,j,e,acc)=>((i,j),e) :: acc) [] upperRight

    val cmResult = foldl dup [] [(0,1), (1,1), (0,2), (1,2)]

    val cmTest = cm = cmResult

    (* Print test results *)
    val _ = if rmTest then
                print "RowMajor test: PASSED\n"
            else
                print "RowMajor test: FAILED\n"

    val _ = if cmTest then
                print "ColMajor test: PASSED\n"
            else
                print "ColMajor test: FAILED\n"

    val _ = if rmTest andalso cmTest then
                print "All array2 tests completed successfully!\n"
            else
                print "Some array2 tests FAILED!\n"
(*
end
*)
