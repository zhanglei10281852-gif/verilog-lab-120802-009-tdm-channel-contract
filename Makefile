IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
OUT ?= out
CASE ?= live-capture-split
TOP ?= capture_tap
RTL ?= rtl/capture_tap.v

.PHONY: trace synth

trace:
	mkdir -p $(OUT)
	$(IVERILOG) -g2005 -Wall -s capture_tb -o $(OUT)/capture.vvp tb/capture_tb.v
	$(VVP) $(OUT)/capture.vvp +input=captures/$(CASE).dat +wave=$(OUT)/$(CASE).vcd

synth:
	mkdir -p $(OUT)
	$(YOSYS) -Q -T -p 'read_verilog $(RTL); hierarchy -check -top $(TOP); proc; select -assert-none t:$$dlatch t:$$adlatch t:$$dlatchsr; synth -top $(TOP); check -assert; stat; write_json $(OUT)/$(TOP).json' > $(OUT)/$(TOP).synth.log
	grep -E 'Found and reported 0 problems|Number of cells:' $(OUT)/$(TOP).synth.log | tail -n 3
