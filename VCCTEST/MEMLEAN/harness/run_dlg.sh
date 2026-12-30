#!/bin/bash
# MEMLEAN post-dialog memory reading (mode D) on the UTLHOME baseline and on MEMLEAN, in parallel.
cd <repo>
export OPS_FAST=1 MSYS2_ENV_CONV_EXCL=UT_DIR COLORFOG_DECB="<home>/Documents/My Data/coco/toolshed-2.2/decb" UT_TIMEOUT=900
R=./VCCTEST/MEMLEAN/harness/utrun.sh
$R D bD VCCTEST/UTLHOME/UTLHOME.DSK VCCTEST/UTLHOME/CFUTILS.DSK 17903 > .scratch/ml-bD.out 2>&1 &
sleep 15
$R D mD VCCTEST/MEMLEAN/MEMLEAN.DSK VCCTEST/MEMLEAN/CFUTILS.DSK 17778 > .scratch/ml-mD.out 2>&1 &
wait
echo ALLDONE
