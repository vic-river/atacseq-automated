#!/bin/bash

#SBATCH --time=02:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=2
#SBATCH --job-name=subsample
#SBATCH --partition=shared-cpu

# Module Loading : Always check compatibilities using module spider X
ml GCC/13.3.0 seqtk/1.4

# Path Defining
RAW_DIR="/home/users/d/deriver2/ATACseq/raw_fastq"
TEST_DIR="/home/users/d/deriver2/ATACseq/test_fastq"

mkdir -p "$TEST_DIR"

# The Loop
for r1_file in "$RAW_DIR"/*_R1_001.fastq.gz; do

    # Get the filename (e.g., Sample1_R1_001.fastq.gz)
    filename=$(basename "$r1_file")
    
    # Figure out the R2 filename (replace R1 with R2)
    r2_file="${r1_file/_R1_/_R2_}"
    r2_filename="${filename/_R1_/_R2_}"

    echo "Subsampling $filename..."

    # Run seqtk on R1
    # -s100 : Sets the random seed to 100 (Must be constant!)
    # 500000 : Number of reads to keep
    seqtk sample -s100 "$r1_file" 500000 \
    | gzip > "${TEST_DIR}/${filename}"

    # Run seqtk on R2
    # MUST use -s100 again so the pairs match!
    seqtk sample -s100 "$r2_file" 500000 \
    | gzip > "${TEST_DIR}/${r2_filename}"
 
done

echo "Done! Your mini-dataset is ready in $TEST_DIR"
