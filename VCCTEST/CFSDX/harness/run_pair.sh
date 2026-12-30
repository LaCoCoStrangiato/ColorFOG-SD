#!/bin/bash
# CFSDX focused verification: mode S on the MEMLEAN baseline and on CFSDX, in parallel.
cd <repo>
export OPS_FAST=1 MSYS2_ENV_CONV_EXCL=UT_DIR COLORFOG_DECB="<home>/Documents/My Data/coco/toolshed-2.2/decb" UT_TIMEOUT=1200
R=./VCCTEST/CFSDX/harness/utrun.sh
$R S bS VCCTEST/MEMLEAN/MEMLEAN.DSK VCCTEST/MEMLEAN/CFUTILS.DSK 17778 > .scratch/cs-bS.out 2>&1 &
sleep 20
$R S cS VCCTEST/CFSDX/CFSDX.DSK VCCTEST/CFSDX/CFUTILS.DSK 17778 > .scratch/cs-cS.out 2>&1 &
wait
echo ALLDONE
