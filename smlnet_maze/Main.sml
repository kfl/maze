structure Main  :> 
sig
  val main : unit -> unit
end
=
struct

fun main () = 
    let val maze = Maze.make 20 20 NONE
    in  Maze.printMaze maze
    end

end