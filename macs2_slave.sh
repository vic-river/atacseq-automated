#!/bin/bash

#SBATCH --time=12:00:00
#SBATCH --mem=40G
#SBATCH --partition=shared-cpu
#SBATCH --cpus-per-task=8

set -e 
set -o pipefail 


# Load  modules
ml GCC/12.3.0 OpenMPI/4.1.5 MACS2/2.2.9.1


##basename for output
base=$(basename "$file" .QualTrim_NoDup_NochrM_SortedByCoord.bam)


# Run MACS2 to call peaks on the filtered BAM file
macs2 callpeak \
    --format BAMPE  \
    --call-summits \
    --keep-dup all \
    -B \
    --SPMR \
    -g mm \
    -t "$file" \
    -n "${base}" \
    --outdir "${OUTPUT_FOLDER}/${base}.MACS"


mkdir -p "${OUTPUT_FOLDER}/summits"
mkdir -p "${OUTPUT_FOLDER}/narrowPeaks"


cp -u "${OUTPUT_FOLDER}/${base}.MACS"/*summits.bed "${OUTPUT_FOLDER}/summits/"
cp -u "${OUTPUT_FOLDER}/${base}.MACS/"*narrowPeak "${OUTPUT_FOLDER}/narrowPeaks/"
