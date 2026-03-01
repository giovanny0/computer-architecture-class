# ---- Single-file submission ----
SRC := project_phase1.v
TB  :=

TOP := tb_top
OUT := sim.out
VCD := wave.vcd

# Icarus Verilog
IVERILOG := iverilog
VVP      := vvp

all: sim

build:
	$(IVERILOG) -g2012 -o $(OUT) -s $(TOP) $(SRC) $(TB)

sim: build
	$(VVP) $(OUT)

wave: sim
	gtkwave $(VCD)

clean:
	rm -f $(OUT) $(VCD)
