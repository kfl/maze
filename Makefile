# Makefile for Moscow ML Maze project

# Compiler and tools
MOSMLHOME = $(HOME)/projects/mosml
MOSMLTOOLS = camlrunm $(MOSMLHOME)/tools
MOSMLC = mosmlc -c -liberal
MOSMLL = mosmlc
MOSMLDEP = $(MOSMLTOOLS)/mosmldep
CUTDEPS = $(MOSMLTOOLS)/cutdeps

# Units for dependency tracking
MAZE_UNITS = -structure Simpset uf Maze Main

# Source files
SIGS = Simpset.sig uf.sig
SRCS = Simpset.sml uf.sml Maze.sml
MAIN = Main.sml

# Test/additional source files
TEST_SIGS = Marray2.sig
TEST_SRCS = Marray2.sml

# Derived object files
UIS = $(SIGS:.sig=.ui)
UOS = $(SRCS:.sml=.uo)
TEST_UIS = $(TEST_SIGS:.sig=.ui)
TEST_UOS = $(TEST_SRCS:.sml=.uo)

# Default target
all: maze

#### Build maze executable
maze: Simpset.uo uf.uo Maze.uo Main.uo
	$(MOSMLL) Simpset.uo uf.uo Maze.uo Main.uo -o $@


#### Benchmarking of different union-find implementations
# List of (name:description) pairs (using _ as placeholder for spaces in descriptions)
BENCH_SPECS = \
  UnionFind:path_compression \
  UnionFind1:pair_ref,_path_compression \
  UnionFind2:single_root_ref \
  UnionFind3:double_ref,_union_by_size \
  UnionFind4:union_by_rank \
  UnionFindA:array-based,_union_by_size

# Extract .uo files from specs
BENCH_UOS = $(foreach spec,$(BENCH_SPECS),$(firstword $(subst :, ,$(spec))).uo)

bench: $(BENCH_UOS) bench.sml
	@echo "Building benchmark executable..."
	@$(MOSMLL) $(BENCH_UOS) -toplevel bench.sml -o bench

# Benchmark union-find implementations with hyperfine
benchmark: bench
	@echo "Benchmarking union-find implementations with n=100000..."
	@echo ""
	hyperfine --warmup 3 --export-markdown benchmark_results.md \
		$(foreach spec,$(BENCH_SPECS),--command-name "$(firstword $(subst :, ,$(spec))) ($(subst _, ,$(lastword $(subst :, ,$(spec)))))" './bench $(firstword $(subst :, ,$(spec))) 100000')



#### Run tests interactively (using 'use' to load source directly)
test: $(UOS) $(TEST_UIS) $(TEST_UOS)
	@echo "Running union-find tests..."
	@echo 'load "Random"; load "UnionFind"; open UnionFind; use "testunionfind.sml";' | mosml -P full -quietdec
	@echo ""
	@echo "Running array2 tests..."
	@echo 'load "Marray2"; use "testarray2.sml";' | mosml -P full -quietdec

#### Interactive toplevel with modules loaded
repl: $(UOS)
	$(MOSMLL) -P full

# Suffix rules for compilation (only used if rules below don't apply)
.SUFFIXES :
.SUFFIXES : .sig .sml .ui .uo

.sig.ui:
	$(MOSMLC) $<

.sml.uo:
	$(MOSMLC) $<

# Automatic dependency generation, broken
depend:
	@echo "Ups, currently broken, there should be a backup in Makefile.bak"
	rm -f Makefile.bak
	mv Makefile Makefile.bak
	$(CUTDEPS) < Makefile.bak > Makefile
	$(MOSMLDEP) $(MAZE_UNITS) >> Makefile

# Clean targets
clean:
	rm -f *.ui *.uo
	rm -f maze bench
	rm -f benchmark_results.md
	rm -f *~ *.bak

distclean: clean
	rm -f *.ui *.uo
	rm -f maze

.PHONY: all depend test repl bench benchmark clean distclean

### DO NOT DELETE THIS LINE
UnionFind.uo: UnionFind.ui
Main.uo: Maze.uo
uf.uo: uf.ui UnionFind3.uo
Simpset.uo: Simpset.ui
Wallset.uo: Wallset.ui
Maze.uo: Simpset.ui uf.ui
Marray2.uo: Marray2.ui
UnionFindA.uo: UnionFindA.ui
UnsafeArray.uo: UnsafeArray.ui
