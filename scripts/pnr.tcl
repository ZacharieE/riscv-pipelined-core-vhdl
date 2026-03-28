# -----------------------------------------------------------------------------
# File        : pnr.tcl
# Project     : RISC-V Processor
# Description : Place-and-route script for the digital ASIC implementation flow
#               of the RISC-V core.
#
# Flow stages:
#   1. Design initialization
#   2. Floorplanning
#   3. Power planning
#   4. I/O pin assignment
#   5. Placement
#   6. Clock tree synthesis (CTS)
#   7. Routing
#   8. Post-route extraction and optimization
#   9. Physical verification (DRC / connectivity)
#  10. Final timing analysis and export
#
# Notes:
# - This script assumes the required environment variables are already defined:
#     SYN_NET_DIR, CONST_DIR, PNR_REP_DIR, PNR_DIR, PNR_NET_DIR
# - Tool/library names are kept as used in the academic project flow.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Design initialization
# -----------------------------------------------------------------------------

# Reference OpenAccess libraries
set init_oa_ref_lib [list gsclib045_tech gsclib045 gpdk045 giolib045]

# Input synthesized netlist and top-level design settings
set init_verilog       $::env(SYN_NET_DIR)/riscv_core.syn.v
set init_design_settop 1
set init_top_cell      riscv_core
set init_gnd_net       VSS
set init_pwr_net       VDD
set init_mmmc_file     $::env(CONST_DIR)/mmmc.tcl

# Initialize design database
init_design

# -----------------------------------------------------------------------------
# Floorplanning
# -----------------------------------------------------------------------------

# Define initial floorplan
floorPlan -site CoreSite -r 0.9 0.6 1 1 1 1

# -----------------------------------------------------------------------------
# Power planning
# -----------------------------------------------------------------------------

# Connect global power and ground nets
globalNetConnect VDD -type pgpin -pin VDD -inst * -override
globalNetConnect VSS -type pgpin -pin VSS -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

# Add vertical power stripes
addStripe -nets VDD -layer Metal1 -direction vertical -width 0.6 \
          -number_of_sets 1 -start_from left -start_offset -0.8

addStripe -nets VSS -layer Metal1 -direction vertical -width 0.6 \
          -number_of_sets 1 -start_from right -start_offset -0.8

# Route power nets
sroute -nets {VDD VSS} -connect {corePin floatingStripe}

# -----------------------------------------------------------------------------
# I/O pin assignment
# -----------------------------------------------------------------------------

setPinAssignMode -pinEditInBatch true

# Clock, reset, and scan-related inputs
editPin -pin [list i_clk i_rstn i_scan_en] \
        -edge 1 -layer 4 -spreadType SIDE \
        -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise \
        -pinWidth 0.06 -pinDepth 0.335 -fixOverlap 1

# Memory control outputs
editPin -pin [list o_imem_en o_dmem_en o_dmem_we] \
        -edge 3 -layer 4 -spreadType SIDE \
        -offsetEnd 2 -offsetStart 2 -spreadDirection counterclockwise \
        -pinWidth 0.06 -pinDepth 0.335 -fixOverlap 1

# Instruction memory address outputs
editPin -pin [list o_imem_addr[0] o_imem_addr[1] o_imem_addr[2] o_imem_addr[3] o_imem_addr[4] \
                   o_imem_addr[5] o_imem_addr[6] o_imem_addr[7] o_imem_addr[8]] \
        -edge 0 -layer 3 -spreadType SIDE \
        -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise \
        -pinWidth 0.06 -pinDepth 0.335 -fixOverlap 1

# Data memory address outputs
editPin -pin [list o_dmem_addr[0] o_dmem_addr[1] o_dmem_addr[2] o_dmem_addr[3] o_dmem_addr[4] \
                   o_dmem_addr[5] o_dmem_addr[6] o_dmem_addr[7] o_dmem_addr[8]] \
        -edge 0 -layer 3 -spreadType SIDE \
        -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise \
        -pinWidth 0.06 -pinDepth 0.335 -fixOverlap 1

# Data memory write bus outputs
editPin -pin [list o_dmem_write[0]  o_dmem_write[1]  o_dmem_write[2]  o_dmem_write[3] \
                   o_dmem_write[4]  o_dmem_write[5]  o_dmem_write[6]  o_dmem_write[7] \
                   o_dmem_write[8]  o_dmem_write[9]  o_dmem_write[10] o_dmem_write[11] \
                   o_dmem_write[12] o_dmem_write[13] o_dmem_write[14] o_dmem_write[15] \
                   o_dmem_write[16] o_dmem_write[17] o_dmem_write[18] o_dmem_write[19] \
                   o_dmem_write[20] o_dmem_write[21] o_dmem_write[22] o_dmem_write[23] \
                   o_dmem_write[24] o_dmem_write[25] o_dmem_write[26] o_dmem_write[27] \
                   o_dmem_write[28] o_dmem_write[29] o_dmem_write[30] o_dmem_write[31]] \
        -edge 0 -layer 3 -spreadType SIDE \
        -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise \
        -pinWidth 0.06 -pinDepth 0.335 -fixOverlap 1

# -----------------------------------------------------------------------------
# Pre-placement timing analysis
# -----------------------------------------------------------------------------

timeDesign -prePlace -outDir $::env(PNR_REP_DIR)/timing

# -----------------------------------------------------------------------------
# Placement
# -----------------------------------------------------------------------------

setDesignMode -process 45 -flowEffort standard
setPlaceMode -timingDriven true -place_global_cong_effort auto -place_global_reorder_scan true
setPlaceMode -place_global_reorder_scan false

# Remove scan cells if not used in this implementation flow
deleteAllScanCells

# Place and optimize design
place_opt_design

# -----------------------------------------------------------------------------
# Clock tree synthesis (CTS)
# -----------------------------------------------------------------------------

set_ccopt_property buffer_cells [list CLKBUFX20 CLKBUFX16 CLKBUFX12 CLKBUFX8 CLKBUFX6 CLKBUFX4 CLKBUFX3 CLKBUFX2]
set_ccopt_property inverter_cells [list CLKINVX20 CLKINVX16 CLKINVX12 CLKINVX8 CLKINVX6 CLKINVX4 CLKINVX3 CLKINVX2 CLKINVX1]
set_ccopt_property use_inverters true
set_ccopt_property clock_gating_cells TLATNTSCA*

ccopt_design
optDesign -postCTS

# -----------------------------------------------------------------------------
# Post-CTS timing analysis
# -----------------------------------------------------------------------------

timeDesign -postCTS -outDir $::env(PNR_REP_DIR)/timing
timeDesign -hold -postCTS -outDir $::env(PNR_REP_DIR)/timing

# -----------------------------------------------------------------------------
# Filler insertion
# -----------------------------------------------------------------------------

addFiller -cell FILL32 FILL16 FILL8 FILL4 FILL2 FILL1 -prefix FILLER

# -----------------------------------------------------------------------------
# Routing
# -----------------------------------------------------------------------------

setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -routeWithSIDriven true
routeDesign -globalDetail

# -----------------------------------------------------------------------------
# Post-route extraction and optimization
# -----------------------------------------------------------------------------

setExtractRCMode -engine postRoute
extractRC

setAnalysisMode -analysisType onChipVariation
setAnalysisMode -cppr both

optDesign -postRoute -setup -hold -outDir $::env(PNR_DIR)/opt

# -----------------------------------------------------------------------------
# Physical verification
# -----------------------------------------------------------------------------

# DRC report configuration
set_verify_drc_mode -report $::env(PNR_REP_DIR)/riscv_core.drc.rpt

# Connectivity verification
verifyConnectivity -type all -report $::env(PNR_REP_DIR)/riscv_core.con.rpt

# -----------------------------------------------------------------------------
# Final static timing analysis
# -----------------------------------------------------------------------------

timeDesign -postRoute -outDir $::env(PNR_REP_DIR)/timing
report_timing > $::env(PNR_REP_DIR)/riscv_core.tim.rpt

# -----------------------------------------------------------------------------
# Export final implementation results
# -----------------------------------------------------------------------------

# Final post-route netlist
saveNetlist $::env(PNR_NET_DIR)/riscv_core.pnr.v

# Final timing annotation file
write_sdf -version 2.1 -target_application verilog -interconn noport \
          $::env(PNR_NET_DIR)/riscv_core.pnr.sdf