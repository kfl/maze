(* Main.sml - Command-line interface for maze generator *)

fun printUsage () =
    (print "Usage: maze <rows> <cols> [seed]\n";
     print "\n";
     print "  rows  - Number of rows in the maze (positive integer)\n";
     print "  cols  - Number of columns in the maze (positive integer)\n";
     print "  seed  - Optional random seed (real number)\n";
     print "\n";
     print "Examples:\n";
     print "  maze 10 20        - Generate a 10x20 maze with random seed\n";
     print "  maze 15 30 42.0   - Generate a 15x30 maze with seed 42.0\n";
     print "\n")

fun parseInt s =
    case Int.fromString s of
        SOME n => if n > 0 then SOME n
                  else (print ("Error: " ^ s ^ " must be positive\n"); NONE)
      | NONE => (print ("Error: '" ^ s ^ "' is not a valid integer\n"); NONE)

fun parseReal s =
    case Real.fromString s of
        SOME r => SOME r
      | NONE => (print ("Error: '" ^ s ^ "' is not a valid real number\n"); NONE)

fun main () =
    let val args = CommandLine.arguments ()
    in
        case args of
            [rowStr, colStr] =>
            (case (parseInt rowStr, parseInt colStr) of
                 (SOME rows, SOME cols) =>
                 let val _ = print ("Generating " ^ Int.toString rows ^ "x" ^
                                   Int.toString cols ^ " maze...\n")
                     val maze = Maze.make rows cols NONE
                 in  Maze.printMaze maze;
                     OS.Process.success
                 end
               | _ => (printUsage(); OS.Process.failure))
          | [rowStr, colStr, seedStr] =>
            (case (parseInt rowStr, parseInt colStr, parseReal seedStr) of
                 (SOME rows, SOME cols, SOME seed) =>
                 let val _ = print ("Generating " ^ Int.toString rows ^ "x" ^
                                   Int.toString cols ^ " maze with seed " ^
                                   Real.toString seed ^ "...\n")
                     val maze = Maze.make rows cols (SOME seed)
                 in  Maze.printMaze maze;
                     OS.Process.success
                 end
               | _ => (printUsage(); OS.Process.failure))
          | _ => (printUsage(); OS.Process.failure)
    end

val _ = OS.Process.exit (main ())
