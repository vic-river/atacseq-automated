#!/bin/bash

#SBATCH --time=01:00:00
#SBATCH --mem=8G
#SBATCH --partition=shared-cpu
#SBATCH --cpus-per-task=1
#SBATCH --job-name=consensus

set -e
set -o pipefail

# Module loading : Always check compatibilities via "module spider"
ml GCC/10.3.0 BEDTools/2.30.0

# Path defining
BASE_PEAKS_DIR="/home/users/d/deriver2/ATACseq/peaks"

# INPUT: folder where macs2_slave.sh put the individual files
INPUT_DIR="${BASE_PEAKS_DIR}/narrowPeaks"

# OUTPUT: new folder for the merged result
OUTPUT_DIR="${BASE_PEAKS_DIR}/consensus"
mkdir -p "$OUTPUT_DIR"

echo "Starting Consensus Step..."
echo "Looking for .narrowPeak files in: $INPUT_DIR"

# Consensus Generation Logic :
# 1. cat:      Combine all individual peak files into one massive stream of text.
# 2. cut:      Keep only the first 3 columns (Chr, Start, End). We don't need p-values for merging.
# 3. sort:     Sort by Chromosome (k1) then Start Position (k2, numeric). Required for merging.
# 4. merge:    Smash overlapping peaks into single wider peaks.

cat "${INPUT_DIR}"/*.narrowPeak \
| cut -f 1-3 \
| sort -k1,1 -k2,2n \
| bedtools merge -i - \
> "${OUTPUT_DIR}/consensus_peaks.bed"

echo "Success! Consensus file created at:"
echo "${OUTPUT_DIR}/consensus_peaks.bed"
