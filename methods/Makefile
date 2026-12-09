# Method 1: outside_in_beam/outside_in_beam     Method 2: joint_motif_refuter/joint_motif_refuter      Author: Pomirleanu Vlad-Andrei
CXX ?= c++
CXXFLAGS ?= -O3 -march=native -std=c++17 -pthread
PROGS = joint_motif_refuter/joint_motif_refuter outside_in_beam/outside_in_beam
all: $(PROGS)
%: %.cpp include/full_turner.hpp include/fast.hpp include/motif.hpp include/prover.hpp
	$(CXX) $(CXXFLAGS) -Iinclude -o $@ $<
clean:
	rm -f $(PROGS)
