#!/bin/bash

#SBATCH --time=04:00:00
#SBATCH --mem=32G
#SBATCH --partition=shared-cpu
#SBATCH --cpus-per-task=8
#SBATCH --job-name=count_matrix

set -e
set -o pipefail

# Module Loading : Always check compatibility and Update version number if needed 
ml GCC/11.2.0 Subread/2.0.3  

# Path Defining
BASE_DIR="/home/users/d/deriver2/ATACseq"

# INPUT 1: Consensus Peaks
CONSENSUS_FILE="${BASE_DIR}/peaks/consensus/consensus_peaks.bed"

# INPUT 2: folder containing filtered BAM files
BAM_DIR="${BASE_DIR}/filtered_bam"

# OUTPUT: Where the final matrix will go
OUTPUT_DIR="${BASE_DIR}/counts"
mkdir -p "$OUTPUT_DIR"

echo "Starting Count Matrix Generation..."

# --- 3. Prepare the Annotation (BED -> SAF) ---
# featureCounts prefers "SAF" format for custom peaks. awk converts BED -> SAF 
# We use awk to convert the BED file (Chr, Start, End) into SAF (GeneID, Chr, Start, End, Strand).
# "Peak_"NR gives each peak a unique ID like Peak_1, Peak_2, etc.

echo "Converting consensus BED to SAF format..."
awk 'BEGIN{OFS="\t"; print "GeneID\tChr\tStart\tEnd\tStrand"} {print "Peak_"NR, $1, $2, $3, "+"}' \
    "$CONSENSUS_FILE" > "${OUTPUT_DIR}/consensus.saf"

# featureCounts Logic  
# -p      : Count fragments (paired-end), not just individual reads (Crucial for ATAC!)
# -T 8    : Use 8 CPU threads (matches --cpus-per-task above)
# -F SAF  : Tell it we are using the SAF format we just made
# -a      : The annotation file (our consensus peaks)
# -o      : The output text file

echo "Counting reads across all BAM files..."

featureCounts \
    -p \
    -T 8 \
    -F SAF \
    -a "${OUTPUT_DIR}/consensus.saf" \
    -o "${OUTPUT_DIR}/ATAC_CountMatrix.txt" \
    "${BAM_DIR}"/*.QualTrim_NoDup_NochrM_SortedByCoord.bam

echo "Success!" 
echo "Your final matrix is at: ${OUTPUT_DIR}/ATAC_CountMatrix.txt"
echo "You can now download this single text file to your laptop for R analysis."
