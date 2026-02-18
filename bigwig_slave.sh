#!/bin/bash

#SBATCH --time=12:00:00
#SBATCH --mem=40G
#SBATCH --partition=shared-cpu
#SBATCH --cpus-per-task=8


set -e
set -o pipefail


##load modules
module purge
ml GCC/12.2.0 OpenMPI/4.1.4 deepTools/3.5.5



##basename for output
base=$(basename "$file" .QualTrim_NoDup_NochrM_SortedByCoord.bam)


##filtered_bam to bigwig using deepTools
bamCoverage \
     --binSize 10 \
     --normalizeUsing CPM \
     --effectiveGenomeSize 2652783500 \
     --ignoreForNormalization chrM ChrUn ChrRandom \
     --numberOfProcessors 8 \
     --bam "$file" \
     -o ${OUTPUT_FOLDER}/${base}.bw
