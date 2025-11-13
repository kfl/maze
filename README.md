# Maze Generator

A maze generation program written in Standard ML, implemented using Moscow ML. The project uses a union-find data structure to efficiently generate random mazes using a randomized variant of Kruskal's algorithm.

## Overview

This program generates random mazes by:
1. Starting with a grid where all walls are standing
2. Randomly permuting all walls
3. Knocking down walls that connect different components (using union-find)
4. Stopping when all cells are in the same connected component

The result is a perfect maze (one with exactly one path between any two cells).

## Project Structure

### Core Modules

- **`Maze.sml`** - Main maze generation module
  - `make : int -> int -> real option -> maze` - Generate a maze of given dimensions
  - `printMaze : maze -> unit` - Print maze to stdout in ASCII art
  - `dump : maze -> string` - Export maze data structure
  - `dumpHoles : maze -> string` - Export list of knocked-down walls

- **`uf.sml/uf.sig`** - Union-Find data structure
  - Efficient disjoint-set implementation with path compression
  - Implementation using UnionFind3 (double ref with union by size)
  - Used to track connected components during maze generation

- **`Simpset.sml/Simpset.sig`** - Simple set for tracking wall directions
  - Represents which walls (North, South, East, West) are knocked down

- **`Marray2.sml/Marray2.sig`** - 2D array utilities
  - Enhanced Array2 structure with additional operations

### Test Files

- **`testunionfind.sml`** - Union-find performance and correctness tests
  - Runs 100,000 random union operations
  - Verifies all connected pairs are in same equivalence class

- **`testarray2.sml`** - Array2 folding tests
  - Tests RowMajor and ColMajor traversal orders

## Building

This project uses Moscow ML and follows the recommended Moscow ML Makefile conventions.

### Prerequisites

- [Moscow ML](https://mosml.org/) compiler installed

### Compilation

```bash
# Build all modules
make

# Build and run tests
make test

# Clean build artifacts
make clean

# Start interactive REPL with modules loaded
make repl
```

## Usage

### Command-Line Interface

The simplest way to use the maze generator is via the command-line:

```bash
# Generate a 10x20 maze with random seed
./maze 10 20

# Generate a 15x30 maze with specific seed for reproducibility
./maze 15 30 42.0
```

Example output:
```
$ ./maze 5 10
Generating 5x10 maze...
____________________
|  _ _  |  _|     | |
| | | |  _| |_| |_  |
|_    |_ _  |_ _|  _|
|  _|_ _|    _ _   _|
|_ _|_ _ _|_ _ _|_ _|
```

### Interactive REPL

You can also use the maze generator interactively in Moscow ML:

```sml
(* Load the modules in Moscow ML *)
- load "Maze";

(* Generate a 10x20 maze with random seed *)
- val m = Maze.make 10 20 (SOME 42.0);

(* Print the maze *)
- Maze.printMaze m;
________________________________________
|  _  |  _|_ _   _|_  |  _ _   _   _|_  |
| | |_  |  _   _  |_   _| |    _|  _   _|
|_ _|_   _  | | |_ _ _ _|  _|  _|_| |   |
|  _|  _| |_| |_   _| |_ _|_ _| | |  _|_|
|  _  |   | |_| | | | |   | |      _ _  |
|_| | | |_| |  _|  _    | |_ _| |_   _| |
|_ _   _|_     _ _|_ _| |_   _ _ _|_ _|_|
| | |_|     |_|  _  | | |_ _ _  | | |  _|
|   |  _| |  _  |   |_  |     |     | | |
|_|_ _|_ _|_|_ _|_|_ _|_ _|_|_|_|_|_ _ _|

(* Export maze structure *)
- Maze.dump m;
```

## Algorithm Details

The maze generation uses a **randomized Kruskal's algorithm**:

1. Create a grid of cells, each initially in its own set
2. Create a list of all walls between adjacent cells
3. Randomly permute the wall list
4. For each wall in the permuted list:
   - If the wall separates cells in different sets, knock it down and union the sets
   - If all cells are in one set, stop (maze is complete)

The union-find data structure makes this efficient:
- **Union**: O(α(n)) amortized time per operation
- **Find**: O(α(n)) amortized time per operation
- Where α(n) is the inverse Ackermann function (effectively constant)

## Test Results

Running `make test` produces:

```
Running union-find performance test with n=100000...
User: 0.103  System: 0.002  GC: 0.043  Real: 0.105
Correctness verified: all connected pairs are in the same set.
Test completed successfully!

Running array2 tests...
RowMajor test: PASSED
ColMajor test: PASSED
All array2 tests completed successfully!
```

## Benchmarking Union-Find Implementations

The project includes six different union-find implementations for performance comparison.

### Running Benchmarks

You can benchmark individual implementations or run the full suite:

```bash
# Run a single implementation with n operations
./bench UnionFind 100000

# Run full benchmark suite with hyperfine
make benchmark
```

The benchmark tool (`bench.sml`) uses SML functors to provide a uniform testing interface across different implementations. It performs n random union operations and verifies correctness.

### Implementations

- **UnionFind** - Path compression during find
- **UnionFind1** - Pair ref with path compression
- **UnionFind2** - Single root reference approach
- **UnionFind3** - Double ref with union by size
- **UnionFind4** - Union by rank with path compression
- **UnionFindA** - Array-based with union by size

Sample results (n=100,000 operations):

| Implementation | Mean [ms] | Relative |
|:---|---:|---:|
| UnionFind (path compression) | 178.9 ± 4.4 | 1.54 ± 0.05 |
| UnionFind1 (pair ref, path compression) | 170.5 ± 7.4 | 1.46 ± 0.07 |
| UnionFind2 (single root ref) | 158.3 ± 3.6 | 1.36 ± 0.04 |
| UnionFind3 (double ref, union by size) | 136.5 ± 2.5 | 1.17 ± 0.03 |
| UnionFind4 (union by rank) | 153.2 ± 4.2 | 1.32 ± 0.04 |
| UnionFindA (array-based, union by size) | 116.5 ± 1.9 | **1.00** ⭐ |

**UnionFindA** is the fastest implementation, about 17% faster than UnionFind3 and 32-54% faster than other implementations!

## File History

This code appears to be from 2012 based on file timestamps. The implementation has been updated with:
- Modern Moscow ML Makefile conventions
- Automated tests with correctness checking
- Performance benchmarks

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
