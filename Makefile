# Makefile for Moscow ML Maze project
# Following Moscow ML recommended practices

# Compiler and tools
MOSMLHOME = $(HOME)/mosml
MOSMLTOOLS = camlrunm $(MOSMLHOME)/tools
MOSMLC = mosmlc -c -liberal
MOSMLL = mosmlc
MOSMLDEP = $(MOSMLTOOLS)/mosmldep
CUTDEPS = $(MOSMLTOOLS)/cutdeps

# Units for dependency tracking
UNITS = -structure Simpset uf Maze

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

# Build executable
maze: $(UOS) $(MAIN)
	$(MOSMLL) -structure -o maze Simpset.ui uf.ui Maze.ui $(MAIN)

# Suffix rules for compilation (only used if rules below don't apply)
.SUFFIXES :
.SUFFIXES : .sig .sml .ui .uo

.sig.ui:
	$(MOSMLC) $<

.sml.uo:
	$(MOSMLC) $<

# Run tests interactively (using 'use' to load source directly)
test: $(UOS) $(TEST_UIS) $(TEST_UOS)
	@echo "Running union-find tests..."
	@echo 'load "Random"; use "UnionFind.sml"; use "testunionfind.sml";' | mosml -P full -quietdec
	@echo ""
	@echo "Running array2 tests..."
	@echo 'load "Marray2"; use "testarray2.sml";' | mosml -P full -quietdec

# Interactive toplevel with modules loaded
repl: $(UOS)
	$(MOSMLL) -P full

# Automatic dependency generation
depend:
	rm -f Makefile.bak
	mv Makefile Makefile.bak
	$(CUTDEPS) < Makefile.bak > Makefile
	$(MOSMLDEP) $(UNITS) >> Makefile

# Clean targets
clean:
	rm -f $(UIS) $(UOS) $(TEST_UIS) $(TEST_UOS)
	rm -f maze
	rm -f *~ *.bak

distclean: clean
	rm -f *.ui *.uo
	rm -f maze

.PHONY: all depend test repl clean distclean

### DO NOT DELETE THIS LINE
Simpset.ui: Simpset.sig
	$(MOSMLC) -structure Simpset.sig
Simpset.uo: Simpset.sml Simpset.ui
	$(MOSMLC) -structure Simpset.sml
uf.ui: uf.sig
	$(MOSMLC) -structure uf.sig
uf.uo: uf.sml uf.ui
	$(MOSMLC) -structure uf.sml
Maze.uo: Maze.sml Simpset.uo uf.uo
	$(MOSMLC) -structure Simpset.ui uf.ui Maze.sml
Marray2.ui: Marray2.sig
	$(MOSMLC) Marray2.sig
Marray2.uo: Marray2.sml Marray2.ui
	$(MOSMLC) Marray2.sml
