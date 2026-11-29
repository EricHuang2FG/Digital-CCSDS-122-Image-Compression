quit -sim

vlib work;

vlog ../../rtl/dwt/*.sv
vlog *.sv

vsim work.high_pass_tb -Lf 220model -Lf altera_mf_ver -Lf verilog

log -r /*

# do wave.do

run 100 ns
