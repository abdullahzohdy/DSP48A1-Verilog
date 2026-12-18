vlib work
vlog add_sub.v DFF_asyncrst.v DFF_syncrst.v DSP48A1_tb.v DSP48A1.v pipeline_sel.v
vsim -voptargs=+acc work.DSP48A1_tb
add wave *
run -all
#quit -sim