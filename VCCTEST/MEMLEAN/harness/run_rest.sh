#!/bin/bash
# MEMLEAN remaining pass (mode R) on the UTLHOME baseline and on MEMLEAN, in parallel, with a longer harness timeout.
cd <repo>
export OPS_FAST=1 MSYS2_ENV_CONV_EXCL=UT_DIR COLORFOG_DECB="<home>/Documents/My Data/coco/toolshed-2.2/decb" UT_TIMEOUT=1500
R=./VCCTEST/MEMLEAN/harness/utrun.sh
$R R bR VCCTEST/UTLHOME/UTLHOME.DSK VCCTEST/UTLHOME/CFUTILS.DSK 17903 > .scratch/ml-bR.out 2>&1 &
sleep 20
$R R mR VCCTEST/MEMLEAN/MEMLEAN.DSK VCCTEST/MEMLEAN/CFUTILS.DSK 17778 > .scratch/ml-mR.out 2>&1 &
wait
echo ALLDONE
